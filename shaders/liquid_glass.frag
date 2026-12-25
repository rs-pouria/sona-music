#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uPrimary;
uniform vec3 uSecondary;
uniform float uStrength;

out vec4 fragColor;

// Fast GPU-native liquid glass caustic & chromatic rim shimmer (120 FPS, zero blur stall!)
void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 p = uv * 2.0 - 1.0;

  // Gentle flowing liquid caustics
  float w1 = sin(p.x * 2.6 + uTime * 0.55) * cos(p.y * 2.1 - uTime * 0.42);
  float w2 = sin((p.x + p.y) * 1.9 - uTime * 0.36);
  float caustic = smoothstep(0.12, 1.0, (w1 * 0.55 + w2 * 0.45) * 0.5 + 0.5);

  // Subtle corner chromatic refraction pools
  float c1 = 1.0 - smoothstep(0.0, 1.35, length(uv - vec2(0.14 + 0.06 * sin(uTime * 0.3), 0.16)));
  float c2 = 1.0 - smoothstep(0.0, 1.45, length(uv - vec2(0.86 - 0.06 * cos(uTime * 0.25), 0.78)));

  vec3 col = uPrimary * (c1 * 0.20 + caustic * 0.08) + uSecondary * (c2 * 0.18);
  // Crisp soft zenith sheen for optical glass depth
  float sheen = smoothstep(0.55, 0.0, uv.y) * 0.08;
  col += vec3(0.88, 0.94, 1.0) * (sheen + caustic * 0.04);

  float alpha = clamp((c1 * 0.22 + c2 * 0.18 + caustic * 0.10 + sheen) * uStrength, 0.0, 0.32);
  fragColor = vec4(col * alpha, alpha);
}
