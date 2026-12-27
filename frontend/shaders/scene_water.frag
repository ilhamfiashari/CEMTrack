#version 460 core
#include <flutter/runtime_effect.glsl>

// The photographed lake, brought to life, plus the shadows clouds cast on the
// land around it. Drawn over the static plate from the hills down; everything
// it leaves alone is transparent. See assets/auth_lakeside.md.

precision highp float;

uniform vec4 uPlate;     // plate on the canvas: left, top, width, height
uniform vec4 uMotion;    // seconds, gust 0..1, cloud travel (tiles), wave height
uniform vec4 uCamera;    // horizon (plate v), sun u, glitter, caustics
uniform vec4 uShade;     // cloud shadow strength, fresnel strength, whitecaps,
                         // camera height times focal length (plate heights)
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

// One train of wind waves [size] metres from crest to crest. Crests are
// narrow and troughs wide; [warp] bends them so no two run parallel. Adds the
// slope to xy and the height to z.
vec3 train(vec2 at, vec2 way, float size, float steep, float warp, float row) {
  float k = 6.2832 / size;
  float fade = 1.0 / (1.0 + row * row * 9.0 / (size * size));
  float phase = k * dot(way, at) - sqrt(9.81 * k) * uMotion.x * .8 + warp * (1.5 + 9.0 / size);
  float high = exp(sin(phase) - 1.0) * steep * fade;
  return vec3(-way * cos(phase) * high, high);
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
  // Far out no single wave is wider than a pixel; what is left are level
  // bands of rougher and smoother water. The softer power keeps them level.
  vec2 p = vec2((uv.x - .5) * .24 / pow(d, .42), -log(d) * .30);
  float drift = t * .012;
  vec2 swell = noise(p * vec2(2.6, 7.0) + vec2(-drift, drift * .8)).rg;
  vec2 chop = noise(p * vec2(6.3, 19.0) + vec2(-drift * 2.4, -drift * 1.7) + .37).gr;
  float near = smoothstep(.012, .20, d);
  vec2 far = (swell - .5) * .55 + (chop - .5) * .80;

  // Closer in, the lake is a plane seen in the photograph's perspective and
  // carries real waves in metres, each kind fading out where it would be
  // finer than a row of pixels.
  float away = uShade.w / max(d, .02);
  vec2 at = vec2((uv.x - .5) * 1.155 * away, away);
  float row = away * away / (uShade.w * uPlate.w);
  float force = uMotion.w;
  float gusty = .8 + .4 * uMotion.y;
  // Gusts travel over the lake as darker, rougher patches.
  vec2 patch_ = noise(at / 95.0 + vec2(-t * .016, t * .010)).rg;
  vec2 warp = noise(at / vec2(58.0, 41.0) + vec2(-t * .006, t * .012)).gr * 8.0;
  float lively = smoothstep(.30, .70, patch_.r) * .9 + .45;
  vec3 sea = train(at, vec2(.42, -.91), 13.0, .66 * max(force - 1.0, 0.0), warp.x * 1.6, row);
  sea += train(at, vec2(-.12, -.99), 7.4, .52 * max(force - .75, 0.0), warp.y * 1.5, row);
  sea += train(at, vec2(.70, -.71), 3.4, .26 * force, warp.x + warp.y, row);
  sea += train(at, vec2(-.30, -.95), 2.1, .24 * force, warp.y * 1.7, row);
  sea += train(at, vec2(.52, -.85), 1.25, .20 * force, warp.x * 2.3, row);
  vec2 curl = noise(at * vec2(.22, .30) + vec2(-t * .10, t * .13)).rg +
              noise(at * vec2(.31, .37) + vec2(t * .05, t * .17) + .37).gr - 1.0;
  float clearRow = 1.0 / (1.0 + row * row * 4.0);
  vec2 slope = (far * force * mix(1.0, .35, clearRow) +
                sea.xy * lively * 1.6 + curl * clearRow * .55 * force) * gusty;

  // Refraction and reflection both bend with the slope. The mask keeps the
  // bent ray in the water so the shore never smears into the lake.
  vec2 bend = slope * vec2(.0060, .0170) * mix(.32, 1.0, near);
  bend *= smoothstep(.15, .9, texture(uMask, uv + bend).r);
  // Two rays through each wave: the ripples frozen in the photograph melt
  // and only the moving ones are left.
  vec2 lens = vec2(.0012, .0034) * near;
  vec3 water = (texture(uPhoto, uv + bend + lens).rgb +
                texture(uPhoto, uv + bend * .6 - lens).rgb) * .5;

  // Schlick fresnel around the photograph's own angle: faces tilted away
  // mirror more sky, faces tilted to the viewer show the darker body.
  float facing = clamp(d * 1.9 + .10 + slope.y * .55, 0.0, 1.0);
  float flatFacing = clamp(d * 1.9 + .10, 0.0, 1.0);
  float fresnel = .02 + .98 * pow(1.0 - facing, 5.0);
  float change = (fresnel - (.02 + .98 * pow(1.0 - flatFacing, 5.0))) * uShade.y;
  water = mix(water, uSky, clamp(change, 0.0, 1.0) * .45);
  water *= 1.0 + min(change, 0.0) * .42;
  // Backs of the waves mirror the sky above, their faces show the depth.
  float lift = clamp(slope.y, -.9, .9);
  water = mix(water, uSky, max(lift, 0.0) * .34 / (.7 + .3 * force) * uShade.y * mix(.5, 1.0, near));
  water *= 1.0 + min(lift, 0.0) * .46;

  // Cook-Torrance style sun glitter (GGX lobe, wind-roughened).
  vec3 n = normalize(vec3(slope.x * 1.25, 1.0, slope.y * 1.25));
  vec3 l = normalize(vec3((uCamera.y - uv.x) * 1.5, .34, -1.0));
  vec3 v = normalize(vec3((.5 - uv.x) * .6, d * 1.1 + .06, 1.0));
  float nh = max(dot(n, normalize(l + v)), 0.0);
  float a2 = .0030;
  float k = nh * nh * (a2 - 1.0) + 1.0;
  float glitter = min(a2 / (3.1416 * k * k), 3.0) * uCamera.z;
  water += uSun * glitter * (.25 + fresnel) * (1.0 - shadow);

  // Whitecaps: crests that lean over break into foam and leave streaks.
  if (uShade.z > .01) {
    float breaks = noise(at / vec2(21.0, 29.0) + vec2(-t * .05, t * .06)).g;
    float lace = noise(vec2(at.x * .21, at.y * .30) + vec2(-t * .07, t * .10)).r;
    float crest = sea.z * lively * gusty;
    float foam = smoothstep(.55, 1.25, crest + (lace - .5) * 1.1) *
                 smoothstep(.50, .66, breaks) * (.35 + .65 * smoothstep(.35, .6, lace));
    // Foam left behind lies in thin streaks along the wind.
    foam += .16 * smoothstep(.54, .70, noise(vec2(at.x * .05 + at.y * .02, at.y * .22) + vec2(-t * .012, t * .05)).g);
    water = mix(water, uSky * 1.12 + .04, clamp(foam, 0.0, 1.0) * uShade.z * .70);
  }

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
