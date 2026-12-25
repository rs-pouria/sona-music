#include <flutter/runtime_effect.glsl>

uniform vec2 uSize;
uniform float uTime;
uniform vec3 uPrimary;
uniform vec3 uSecondary;
uniform float uStrength;
uniform float uMode; // 0.0 = Soft Glass, 0.5 = Hybrid, 1.0 = Liquid Glass

out vec4 fragColor;

float hash(vec2 p) {
  return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

// Commercial-grade single-pass Liquid Glass & Soft Glass GLSL shader:
// - Chromatic dispersion meniscus in Liquid mode (uMode -> 1.0)
// - Velvety diffused opal bloom in Soft mode (uMode -> 0.0)
// - Subtle anti-banding frosted micro-grain on OLED displays
void main() {
  vec2 uv = FlutterFragCoord().xy / max(uSize, vec2(1.0));
  vec2 p = uv * 2.0 - 1.0;

  // Flowing organic liquid caustics
  float w1 = sin(p.x * 2.5 + uTime * 0.52) * cos(p.y * 2.0 - uTime * 0.40);
  float w2 = sin((p.x - p.y) * 1.8 - uTime * 0.34);
  float caustic = smoothstep(0.08, 1.0, (w1 * 0.55 + w2 * 0.45) * 0.5 + 0.5);

  // Subtle RGB chromatic dispersion shift for Liquid Glass mode
  float disp = mix(0.0, 0.032, uMode);
  vec2 poolA = vec2(0.16 + 0.06 * sin(uTime * 0.28), 0.14);
  vec2 poolB = vec2(0.84 - 0.06 * cos(uTime * 0.24), 0.78);

  float rA = 1.0 - smoothstep(0.0, 1.38, length(uv - poolA + vec2(disp, 0.0)));
  float gA = 1.0 - smoothstep(0.0, 1.38, length(uv - poolA));
  float bA = 1.0 - smoothstep(0.0, 1.38, length(uv - poolA - vec2(disp, 0.0)));
  vec3 prism = vec3(rA, gA, bA);

  float softBloom = 1.0 - smoothstep(0.0, 1.65, length(uv - vec2(0.5, 0.24)));
  float cB = 1.0 - smoothstep(0.0, 1.48, length(uv - poolB));

  // Blend Liquid chromatic glass vs Soft velvety opal bloom
  vec3 liquidCol = uPrimary * (prism * 0.24 + caustic * 0.11) + uSecondary * (cB * 0.20);
  vec3 softCol = mix(uPrimary, vec3(0.95, 0.94, 0.98), 0.42) * (softBloom * 0.22 + cB * 0.12);

  vec3 col = mix(softCol, liquidCol, clamp(uMode, 0.0, 1.0));

  // Zenith optical meniscus sheen
  float meniscus = smoothstep(0.50, 0.0, uv.y) * mix(0.12, 0.09, uMode);
  col += vec3(0.92, 0.96, 1.0) * (meniscus + caustic * mix(0.02, 0.06, uMode));

  // Ultra-fine frosted micro-grain to eliminate AMOLED color banding
  float grain = (hash(FlutterFragCoord().xy * 0.65) - 0.5) * mix(0.026, 0.014, uMode);
  col += vec3(grain);

  float alphaBase = mix(softBloom * 0.20 + cB * 0.14 + meniscus, prism.g * 0.22 + cB * 0.18 + caustic * 0.12 + meniscus, uMode);
  float alpha = clamp(alphaBase * uStrength, 0.0, 0.34);
  fragColor = vec4(col * alpha, alpha);
}
