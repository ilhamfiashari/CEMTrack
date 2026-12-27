#version 460 core
#include <flutter/runtime_effect.glsl>

// The photographed lake, brought to life, plus the shadows clouds cast on the
// land around it. Drawn over the static plate from the hills down; everything
// it leaves alone is transparent. See assets/auth_lakeside.md.

precision highp float;

uniform vec4 uPlate;     // plate on the canvas: left, top, width, height
uniform vec4 uMotion;    // seconds, gust 0..1, cloud travel (tiles), wave height
uniform vec4 uCamera;    // horizon (plate v), sun u, glitter, caustics
uniform vec4 uShade;     // cloud shadow strength, fresnel strength, 0, 0
uniform vec3 uSun;       // sun or moon colour
uniform vec3 uSky;       // sky colour mirrored at grazing angles
uniform vec3 uTint;      // light of the hour

uniform sampler2D uPhoto;
uniform sampler2D uMask;   // r water, g open sky, b shallow shore
uniform sampler2D uNoise;  // r, g tiling fbm, b tiling caustic web

out vec4 fragColor;

// The noise tile is 254 px with a one pixel wrapped gutter, so filtering
// never shows a seam although samplers clamp.
vec3 noise(vec2 p) {
  return texture(uNoise, (fract(p) * 254.0 + 1.0) / 256.0).rgb;
}

void main() {
  vec2 uv = (FlutterFragCoord().xy - uPlate.xy) / uPlate.zw;
  vec3 mask = texture(uMask, uv).rgb;
  float t = uMotion.x;

  // Soft shadows of drifting clouds, shared by land and water.
  vec2 ground = vec2(uv.x * .52, uv.y * 1.35);
  float cover = noise(ground - vec2(uMotion.z, uMotion.z * .12)).r * .72 +
                noise(ground * 2.3 - vec2(uMotion.z * 2.3, 0.0) + .41).g * .28;
  float shadow = smoothstep(.44, .72, cover) * uShade.x *
                 smoothstep(.575, .635, uv.y);

  if (mask.r < .004) {
    // Land: only the shadow. It is blue because the sky still lights it.
    fragColor = vec4(vec3(.05, .09, .15) * uTint * shadow, shadow);
    return;
  }

  // Lake surface in perspective: crests shrink and flatten towards the
  // horizon.
  float d = max(uv.y - uCamera.x, .004);
  // A true 1/d widening would shear the sides into rays; the softer power
  // keeps every crest level, as a long lens sees them.
  vec2 p = vec2((uv.x - .5) * .24 / pow(d, .42), -log(d) * .30);
  float drift = t * .010;
  vec2 swell = noise(p * vec2(2.6, 7.0) + vec2(-drift, drift * .8)).rg;
  vec2 chop = noise(p * vec2(6.3, 19.0) + vec2(-drift * 2.4, -drift * 1.7) + .37).gr;
  vec2 fine = noise(p * vec2(15.0, 43.0) + vec2(-drift * 4.6, drift * 3.9) + .71).rg;
  float near = smoothstep(.012, .20, d);
  vec2 slope = ((swell - .5) * .55 + (chop - .5) * .80 + (fine - .5) * .60 * near) *
               uMotion.w * (.8 + .4 * uMotion.y);

  // Refraction and reflection both bend with the slope. The mask keeps the
  // bent ray in the water so the shore never smears into the lake.
  vec2 bend = slope * vec2(.0060, .0150) * mix(.32, 1.0, near);
  bend *= smoothstep(.15, .9, texture(uMask, uv + bend).r);
  vec3 water = texture(uPhoto, uv + bend).rgb;

  // Schlick fresnel around the photograph's own angle: faces tilted away
  // mirror more sky, faces tilted to the viewer show the darker body.
  float facing = clamp(d * 1.9 + .10 + slope.y * .55, 0.0, 1.0);
  float flatFacing = clamp(d * 1.9 + .10, 0.0, 1.0);
  float fresnel = .02 + .98 * pow(1.0 - facing, 5.0);
  float change = (fresnel - (.02 + .98 * pow(1.0 - flatFacing, 5.0))) * uShade.y;
  water = mix(water, uSky, clamp(change, 0.0, 1.0) * .45);
  water *= 1.0 + min(change, 0.0) * .42;

  // Cook-Torrance style sun glitter (GGX lobe, wind-roughened).
  vec3 n = normalize(vec3(slope.x * 1.25, 1.0, slope.y * 1.25));
  vec3 l = normalize(vec3((uCamera.y - uv.x) * 1.5, .34, -1.0));
  vec3 v = normalize(vec3((.5 - uv.x) * .6, d * 1.1 + .06, 1.0));
  float nh = max(dot(n, normalize(l + v)), 0.0);
  float a2 = .0030;
  float k = nh * nh * (a2 - 1.0) + 1.0;
  float glitter = min(a2 / (3.1416 * k * k), 3.0) * uCamera.z;
  water += uSun * glitter * (.25 + fresnel) * (1.0 - shadow);

  // Caustics: sunlight focused by the waves onto the shallow bed.
  vec2 bed = vec2(uv.x * 11.0, uv.y * 15.0) + slope * .5;
  float web = min(noise(bed + vec2(t * .021, t * .013)).b,
                  noise(bed * .83 - vec2(t * .017, -t * .019) + .5).b);
  water += uSun * web * mask.b * uCamera.w * (1.0 - shadow);

  // Light bounced off the far shore's trees warms the water beneath them.
  water *= mix(vec3(1.0), vec3(.985, 1.02, .99), 1.0 - near);
  water *= mix(vec3(1.0), vec3(.70, .78, .88), shadow);

  fragColor = vec4(clamp(water, 0.0, 1.0) * uTint, 1.0) * mask.r +
              vec4(vec3(.05, .09, .15) * uTint * shadow, shadow) * (1.0 - mask.r);
}
