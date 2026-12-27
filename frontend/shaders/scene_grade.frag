#version 460 core
#include <flutter/runtime_effect.glsl>

// Relights the lake photograph for an hour and a weather it was not taken in:
// new sky, light without the photographed sun, distance haze, wet ground.
// Runs once per change of conditions and is kept as an image, so its cost
// never reaches the frame loop. See assets/auth_lakeside.md.

precision highp float;

uniform vec4 uFrame;    // output width, height, horizon v, night
uniform vec4 uAir;      // cloud deck 0..1, fog density, wetness, snow
uniform vec4 uLow;      // low sun: u, strength, height of the glow, twilight
uniform vec4 uBurst;    // photographed sun: u, v, radius, how much to remove
uniform vec4 uTone;     // exposure, sunlight kept, saturation, deck contrast
uniform vec3 uZenith;   // all colours sRGB
uniform vec3 uHorizon;
uniform vec3 uGlow;
uniform vec3 uCloudLit;
uniform vec3 uCloudShade;
uniform vec3 uHaze;
uniform vec3 uKey;      // colour of direct light
uniform vec3 uFill;     // colour of the light from the sky

uniform sampler2D uPhoto;
uniform sampler2D uDepth;  // r distance, g sky, b road
uniform sampler2D uMask;   // r water

out vec4 fragColor;

vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }
float luma(vec3 c) { return dot(c, vec3(.2126, .7152, .0722)); }

float hash(vec2 p) {
  vec3 q = fract(vec3(p.xyx) * .1031);
  q += dot(q, q.yzx + 33.33);
  return fract((q.x + q.y) * q.z);
}

float value(vec2 p) {
  vec2 i = floor(p);
  vec2 f = p - i;
  f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
  float sum = 0.0;
  float gain = .5;
  for (int i = 0; i < 6; i++) {
    sum += value(p) * gain;
    p = mat2(1.6, 1.2, -1.2, 1.6) * p + 17.3;
    gain *= .5;
  }
  return sum;
}

// How strongly the low sun colours a direction.
float glowAt(vec2 uv) {
  vec2 d = vec2((uv.x - uLow.x) * 1.15, (uFrame.z - uv.y) / max(uLow.z, .01));
  return uLow.y * exp(-d.x * d.x * 3.2) * exp(-d.y * d.y * 1.5);
}

// Clear sky without clouds.
vec3 air(vec2 uv) {
  float up = clamp((uFrame.z - uv.y) / uFrame.z, 0.0, 1.0);
  vec3 sky = mix(lin(uHorizon), lin(uZenith), 1.0 - pow(1.0 - up, 2.2));
  float glow = glowAt(uv);
  sky = mix(sky, lin(uGlow), clamp(glow, 0.0, 1.0));
  vec2 d = vec2((uv.x - uLow.x) * 1.54, uv.y - uFrame.z + .035);
  sky += lin(uGlow) * uLow.y * (1.0 - uLow.w) * .9 * exp(-dot(d, d) * 90.0);
  return sky;
}

// Colour of the air itself in a direction: distance fades into this.
vec3 hazeAt(vec2 uv) {
  return mix(lin(uHaze), lin(uGlow), clamp(glowAt(uv) * .75, 0.0, 1.0));
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uFrame.xy;
  vec3 photo = texture(uPhoto, uv).rgb;
  vec3 map = texture(uDepth, uv).rgb;
  float water = texture(uMask, uv).r;
  float night = uFrame.w;
  float deck = uAir.x;
  float open = map.g;
  vec3 base = lin(photo);

  // --- Sky -----------------------------------------------------------------
  float up = clamp((uFrame.z - uv.y) / uFrame.z, 0.0, 1.0);
  vec3 sky = air(uv);
  // Clouds that are in the photograph: they are the red in a blue sky.
  float clearRed = mix(mix(.86, .60, smoothstep(0.0, .9, up)), .05, night);
  float own = smoothstep(clearRed - .03, clearRed + mix(.22, .16, night), photo.r);
  own *= 1.0 - uBurst.w * exp(-dot((uv - uBurst.xy) * vec2(1.54, 1.0),
                                  (uv - uBurst.xy) * vec2(1.54, 1.0)) /
                              (uBurst.z * uBurst.z));
  float sunward = glowAt(uv + vec2(0.0, .10));
  vec3 ownColour = mix(lin(uCloudShade), lin(uCloudLit),
                       clamp(.35 + sunward * .9 + (photo.g - .85) * 1.4, 0.0, 1.0));
  sky = mix(sky, ownColour, own * .80 * (1.0 - deck));

  if (deck > .001) {
    // A deck of stratus seen from below: a plane, so its folds shrink and
    // line up towards the horizon.
    float height = up * uFrame.z + .085;
    vec2 p = vec2((uv.x - .5) * 1.54, 1.0) / height * .95;
    p.y *= 1.25;
    vec2 warp = vec2(fbm(p * .8 + 3.1), fbm(p * .8 + 9.7)) - .5;
    float bulk = fbm(p * .8 + warp * 1.1);
    float fine = fbm(p * 2.6 + warp * 1.6 + 5.0);
    float thick = bulk * .62 + fine * .38;
    // Detail melts into haze far away.
    float seen = smoothstep(0.0, .42, up);
    float fold = clamp((thick - .47) * uTone.w * 4.2 * mix(.35, 1.0, seen) + .5, 0.0, 1.0);
    vec3 grey = mix(lin(uCloudLit), lin(uCloudShade), smoothstep(.05, .95, fold));
    grey = mix(lin(uHorizon), grey, mix(.25, 1.0, seen));
    grey = mix(grey, lin(uGlow), clamp(glowAt(uv), 0.0, 1.0) * .8);
    float covered = smoothstep(1.0 - deck, 1.35 - deck, thick * .9 + deck * .35);
    sky = mix(sky, grey, max(covered, smoothstep(.75, 1.0, deck)));
  }
  sky = mix(sky, hazeAt(uv), 1.0 - exp(-uAir.y * mix(1.9, .60, up)));

  // --- Land ----------------------------------------------------------------
  // The flare around the photographed sun is light in the lens, not on the
  // leaves; take it off before relighting.
  vec2 b = (uv - uBurst.xy) * vec2(1.54, 1.0);
  float flare = uBurst.w * exp(-dot(b, b) / (uBurst.z * uBurst.z));
  vec3 land = base;
  float l = luma(land);
  land = mix(land, vec3(.050, .070, .032) * (.6 + l),
             clamp(flare * smoothstep(.12, .5, l) * 1.25, 0.0, 1.0));
  l = luma(land);
  // Direct sun is what stands out above the shade; the rest is sky light.
  float direct = smoothstep(.09, .50, l) * (1.0 - night);
  vec3 shade = land / (1.0 + direct * (1.0 - uTone.y) * 1.5);
  vec3 soft = mix(vec3(luma(shade)), shade, uTone.z);
  // Leaves in sunlight are yellow because the light is; under cloud they
  // are blue green.
  float leaf = smoothstep(.0, .10, land.g - land.b) * (1.0 - night);
  soft *= mix(vec3(1.0), vec3(.70, .94, 1.12), leaf * (1.0 - uTone.y));
  vec3 light = mix(lin(uFill), lin(uKey), direct * uTone.y);
  // Lamps and windows burn at their own strength.
  float lamp = night * smoothstep(.16, .5, photo.r) * smoothstep(-.05, .15, photo.r - photo.b);
  land = mix(soft * light * uTone.x, base, lamp * .85);

  // No dapples of sun under the trees when there is no sun.
  land = mix(land, vec3(.115, .118, .122) * lin(uFill) * uTone.x * 1.4,
             map.b * deck * .72 * (1.0 - night));
  // Wet asphalt is darker and mirrors the sky at this angle.
  float road = map.b * uAir.z;
  float puddle = smoothstep(.46, .66, fbm(vec2(uv.x * 11.0 + uv.y * 6.0, uv.y * 120.0)));
  vec3 above = mix(air(vec2(uv.x, .30)), lin(uHorizon), .5);
  land = mix(land, land * .44 + above * (.09 + .24 * puddle), road);
  // Snow settles on what faces up and is bright already.
  land = mix(land, vec3(.80, .85, .92) * uTone.x,
             uAir.w * (1.0 - flare) * smoothstep(.10, .55, l) * (1.0 - water) * .55);

  // --- Lake ----------------------------------------------------------------
  // The photograph gives the ripples and the dark reflections of the shore;
  // the new sky gives the colour.
  float depthV = clamp((uv.y - uFrame.z) / (1.0 - uFrame.z), 0.0, 1.0);
  vec3 mirrored = air(vec2(uv.x, uFrame.z * (1.0 - depthV * .9)));
  vec3 cover = mix(lin(uHorizon), mix(lin(uCloudLit), lin(uCloudShade), .5),
                   smoothstep(0.0, .7, depthV));
  mirrored = mix(mirrored, cover, deck);
  mirrored = mix(mirrored, lin(uHaze), 1.0 - exp(-uAir.y));
  float ratio = luma(base) / mix(.62, .035, night);
  vec3 lake = mirrored * pow(clamp(ratio, 0.0, 1.35), mix(1.05, .8, night)) *
              mix(1.0, .80, depthV);
  // Keep some of the photographed body colour (green bays, tree images).
  vec3 body = mix(vec3(luma(base)), base, uTone.z) * lin(uFill) * uTone.x;
  lake = mix(lake, body, mix(.30, .30, night));
  lake = mix(lake, base, lamp * .8);
  land = mix(land, lake, water);

  // --- Air between here and there --------------------------------------------
  float distance = map.r * map.r * 1.5 + map.r * .25;
  float drift = .75 + .5 * fbm(vec2(uv.x * 3.1, uv.y * 9.0) + 2.0);
  float veil = 1.0 - exp(-(uAir.y * 2.6 * drift + uLow.y * .32 * (1.0 - uLow.w * .8) + deck * .20) * distance);
  veil *= 1.0 - lamp * .55;
  land = mix(land, hazeAt(uv), clamp(veil, 0.0, 1.0));

  vec3 colour = mix(land, sky, open);
  colour = pow(clamp(colour, 0.0, 1.0), vec3(1.0 / 2.2));
  // Dither: long gradients otherwise band on 8 bit.
  colour += (hash(FlutterFragCoord().xy) - .5) / 170.0;
  fragColor = vec4(clamp(colour, 0.0, 1.0), 1.0);
}
