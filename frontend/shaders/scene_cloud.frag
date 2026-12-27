#version 460 core
#include <flutter/runtime_effect.glsl>

// One cumulus bank. The shape and the light come from a photographed cloud;
// the noise boils its folds, evaporates and regrows its edges, and gives each
// bank its own outline.

precision highp float;

uniform vec4 uRect;     // bank on the canvas: left, top, width, height
uniform vec4 uPlate;    // plate on the canvas, for the foliage mask
uniform vec4 uSource;   // part of the texture: u, v, width, height (width < 0 mirrors)
uniform vec4 uLife;     // seconds, seed, evaporation 0..1, opacity
uniform vec4 uLight;    // towards the sun (x, y in bank space), silver lining, 0
uniform vec3 uLit;
uniform vec3 uShadeColor;

uniform sampler2D uCloud;
uniform sampler2D uNoise;
uniform sampler2D uMask;  // g open sky

out vec4 fragColor;

vec3 noise(vec2 p) {
  return texture(uNoise, (fract(p) * 254.0 + 1.0) / 256.0).rgb;
}

vec4 cloud(vec2 q) {
  return texture(uCloud, uSource.xy + clamp(q, 0.0, 1.0) * uSource.zw);
}

void main() {
  vec2 uv = (FlutterFragCoord().xy - uRect.xy) / uRect.zw;
  float open = texture(uMask, (FlutterFragCoord().xy - uPlate.xy) / uPlate.zw).g;
  if (open < .004) {
    fragColor = vec4(0.0);
    return;
  }
  vec2 q = vec2(uv.x * uRect.z / uRect.w, uv.y);
  float t = uLife.x;
  vec3 large = noise(q * .34 + uLife.y + vec2(-t * .0021, t * .0013));
  vec3 small = noise(q * 1.15 + uLife.y * 1.7 + vec2(-t * .0052, t * .0044));

  // Convection: the crown rolls more than the flat, stable base.
  float rise = 1.0 - smoothstep(.25, 1.0, uv.y);
  vec2 roll = (large.rg - .5) * vec2(.055, .13) * (.35 + rise) +
              (small.rg - .5) * vec2(.018, .050);
  vec4 body = cloud(uv + roll);
  if (body.a < .003) {
    fragColor = vec4(0.0);
    return;
  }

  // Ragged, evaporating outline; solid in the middle.
  vec2 c = (uv - vec2(.5, .58)) * vec2(2.06, 2.12);
  float middle = 1.0 - dot(c, c);
  float keep = middle * 1.35 + (large.g - .5) * .95 + (small.r - .5) * .60;
  float edge = smoothstep(uLife.z - .18, uLife.z + .34, keep);
  // A bank may be only a part of the photograph, so its rectangle can cut
  // through the cloud: fade out before every side, unevenly, so the fade
  // does not draw a straight line of its own.
  float inside = smoothstep(0.0, .12 + .24 * large.r, uv.x) *
                 smoothstep(0.0, .12 + .24 * large.g, 1.0 - uv.x) *
                 smoothstep(0.0, .05 + .14 * small.g, uv.y) *
                 smoothstep(0.0, .05 + .10 * small.r, 1.0 - uv.y);
  float alpha = body.a * edge * inside;

  // The photo's own shading, re-lit for the hour, plus light scattered
  // forward through the thin rim that faces the sun.
  float luma = dot(body.rgb, vec3(.33334)) / max(body.a, .001);
  float lit = smoothstep(.76, .985, luma + (small.g - .5) * .05);
  float ahead = cloud(uv + roll + uLight.xy).a;
  float rim = body.a * (1.0 - ahead) * uLight.z;
  vec3 colour = mix(uShadeColor, uLit, lit * .92 + .08 * rise);
  colour = mix(colour, uLit, clamp(rim + (1.0 - edge) * .35, 0.0, 1.0));
  fragColor = vec4(colour, 1.0) * alpha * uLife.w * open;
}
