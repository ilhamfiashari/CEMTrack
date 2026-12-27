#version 460 core
#include <flutter/runtime_effect.glsl>

// Moves the clouds that are already in the photographed sky. Two copies of
// the photo slide along the wind and hand over to each other while the other
// one jumps back, so the drift never ends and never repeats a hard cut.

precision highp float;

uniform vec4 uPlate;   // plate on the canvas: left, top, width, height
uniform vec4 uDrift;   // cycle 0..1, travel per cycle (plate u), seconds, 0
uniform vec3 uTint;

uniform sampler2D uPhoto;
uniform sampler2D uMask;
uniform sampler2D uNoise;

out vec4 fragColor;

vec3 noise(vec2 p) {
  return texture(uNoise, (fract(p) * 254.0 + 1.0) / 256.0).rgb;
}

void main() {
  vec2 uv = (FlutterFragCoord().xy - uPlate.xy) / uPlate.zw;
  float open = texture(uMask, uv).g;
  if (open < .004) {
    fragColor = vec4(0.0);
    return;
  }
  // Higher cloud is closer to the viewer and crosses the view faster.
  float speed = mix(1.0, .45, smoothstep(.05, .45, uv.y)) * open;
  vec2 curl = (noise(uv * vec2(1.7, 2.6) + uDrift.z * .0016).rg - .5) * .010;
  float a = fract(uDrift.x);
  float b = fract(uDrift.x + .5);
  vec2 along = vec2(1.0, .035) * uDrift.y * speed;
  vec2 pa = uv - along * (a - .5) + curl * open;
  vec2 pb = uv - along * (b - .5) + curl * open;
  // Never pull foliage into the sky: fall back to the photo's own pixel.
  pa = mix(uv, pa, smoothstep(.6, .95, texture(uMask, pa).g));
  pb = mix(uv, pb, smoothstep(.6, .95, texture(uMask, pb).g));
  vec3 sky = mix(texture(uPhoto, pa).rgb, texture(uPhoto, pb).rgb,
                 smoothstep(0.0, 1.0, abs(1.0 - 2.0 * a)));
  fragColor = vec4(sky * uTint, 1.0) * open;
}
