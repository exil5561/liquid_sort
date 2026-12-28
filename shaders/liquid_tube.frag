#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

// A glass tube seen slightly from above, drawn in the tube's own coordinates.
// The liquid is solved against world gravity, so its surface stays level while
// the tube tilts. Keep the geometry constants in sync with TubeGeometry.

uniform vec2 uSize;    // Tube box, logical pixels.
uniform float uTilt;   // Rotation applied by the canvas, radians.
uniform float uSlosh;  // Surface slope from the spring simulation.
uniform float uRipple; // Ripple height, logical pixels.
uniform float uTime;   // Seconds.
uniform float uPx;     // Logical size of one device pixel.
uniform vec4 uBand0;   // Bottom colour, and the y of its upper edge.
uniform vec4 uBand1;
uniform vec4 uBand2;
uniform vec4 uBand3;   // Top colour. Unused bands repeat the one below.
uniform vec4 uRim;     // Halo colour and strength.

out vec4 fragColor;

const float K = 0.17; // Ellipse squash: how far above the tube we look from.

// pow() is undefined for a negative base, so bell curves square by hand.
float bell(float x) { return exp(-x * x); }

// Signed offsets from a liquid level: x = above front edge, y = disc distance.
vec2 levelAt(vec2 p, float top, vec2 right, vec2 up, float squash, float stretch, float wave) {
  vec2 d = vec2(p.x, p.y - top);
  float q = clamp(dot(d, right) / stretch, -1.0, 1.0);
  float v = dot(d, up) - wave;
  float bulge = squash * sqrt(1.0 - q * q);
  return vec2(v + bulge, abs(v) - bulge);
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  float w = uSize.x;
  float outer = w * 0.40;
  float inner = w * 0.345;
  float mouth = w * 0.16;
  float base = uSize.y - w * 0.08 - outer;
  vec2 p = vec2(frag.x - w * 0.5, frag.y);
  float aa = uPx * 0.9;

  float below = max(p.y - base, 0.0);
  float dOuter = length(vec2(p.x, below)) - outer;
  float dInner = length(vec2(p.x, below)) - inner;
  float nx = clamp(p.x / outer, -1.0, 1.0);
  float backRim = mouth - K * outer * sqrt(1.0 - nx * nx);
  float shell = smoothstep(aa, -aa, max(dOuter, backRim - p.y));

  // Most pixels outside the glass are empty; leave before the costly part.
  bool nearLip = abs(p.y - mouth) < K * outer * 1.4;
  if (shell <= 0.0 && uRim.a <= 0.0 && !nearLip) {
    fragColor = vec4(0.0);
    return;
  }

  // Halo for selection, hints and finished tubes.
  vec4 color = vec4(0.0);
  if (uRim.a > 0.0 && shell < 1.0) {
    float away = length(vec2(max(dOuter, 0.0), max(backRim - p.y, 0.0)));
    float halo = uRim.a * exp(-away / (w * 0.085)) * (1.0 - shell);
    halo *= smoothstep(w * 0.34, w * 0.2, away);
    color = vec4(uRim.rgb * halo * 0.75, halo * 0.35);
  }

  if (shell > 0.0) {
    float ny = below / outer;
    float nz = sqrt(max(0.0, 1.0 - nx * nx - ny * ny));
    float edge = pow(1.0 - nz, 2.2);
    vec3 tint = mix(vec3(0.50, 0.68, 1.0), uRim.rgb, min(uRim.a, 1.0) * 0.45);
    vec4 glass = vec4(tint * (0.05 + 0.42 * edge), 0.10 + 0.42 * edge);

    if (uBand0.w > 0.0) {
      float ct = cos(uTilt);
      float st = sin(uTilt);
      vec2 up = vec2(-st, -ct);
      vec2 right = vec2(ct, -st);
      float stretch = inner / max(ct, 0.12);
      // One wave shared by every layer keeps the trigonometry to a minimum.
      float along = dot(vec2(p.x, p.y - uBand3.w), right) * ct;
      float wave = uSlosh * along;
      if (uRipple > 0.02) {
        float turn = along / inner;
        wave += uRipple * sin(turn * 3.6 + uTime * 13.0) *
            cos(turn * 1.7 - uTime * 7.0);
      }

      vec2 surface = levelAt(p, uBand3.w, right, up, K * inner, stretch, wave);
      vec3 liquid = uBand3.rgb;
      float seam = 0.0;
      vec2 l2 = levelAt(p, uBand2.w, right, up, K * inner, stretch, wave);
      vec2 l1 = levelAt(p, uBand1.w, right, up, K * inner, stretch, wave);
      vec2 l0 = levelAt(p, uBand0.w, right, up, K * inner, stretch, wave);
      float blend = max(aa, w * 0.012);
      liquid = mix(liquid, uBand2.rgb, smoothstep(blend, -blend, l2.x));
      liquid = mix(liquid, uBand1.rgb, smoothstep(blend, -blend, l1.x));
      liquid = mix(liquid, uBand0.rgb, smoothstep(blend, -blend, l0.x));
      if (uBand2.w > uBand3.w + 0.5) seam += exp(-abs(l2.x) / (w * 0.02));
      if (uBand1.w > uBand2.w + 0.5) seam += exp(-abs(l1.x) / (w * 0.02));
      if (uBand0.w > uBand1.w + 0.5) seam += exp(-abs(l0.x) / (w * 0.02));

      float inside = smoothstep(aa, -aa, max(dInner, mouth - p.y));
      float body = smoothstep(aa, -aa, surface.x) * inside;
      float disc = smoothstep(aa, -aa, surface.y) * inside * (1.0 - body);

      // Cylinder lighting with the key light at the upper left.
      vec3 n = vec3(p.x / inner, below / inner, 0.0);
      n.z = sqrt(max(0.0, 1.0 - dot(n.xy, n.xy)));
      float diffuse = max(dot(n, vec3(-0.46, -0.28, 0.84)), 0.0);
      float depth = max(-surface.x, 0.0);
      vec3 deep = liquid * liquid * 0.55 + liquid * 0.10;
      vec3 lit = mix(deep, liquid, 0.22 + 0.86 * diffuse);
      lit += liquid * 0.30 * exp(-depth / (w * 0.22)) * n.z;
      // Light focused through the tube gathers on the far side.
      lit += liquid * 0.34 * bell((n.x - 0.52) * 3.4) * n.z;
      lit += liquid * 0.07 * n.z *
          sin(p.x * 6.0 / inner + sin(p.y * 2.4 / inner + uTime * 0.9) * 1.7);
      lit += (vec3(0.16) + liquid * 0.20) * min(seam, 1.0) * n.z;

      // The surface disc: brighter at the far wall, glossy at the near lip.
      vec3 top = mix(liquid, vec3(1.0), 0.24);
      top *= 0.86 + 0.30 * smoothstep(0.0, K * inner * 2.0, surface.x);
      top += 0.30 * exp(-abs(surface.y) / (w * 0.012));

      vec4 fluid = vec4(lit * body + top * disc, body + disc);
      fluid *= 0.97;
      glass = fluid + glass * (1.0 - fluid.a);
      glass.rgb += liquid * (1.0 - fluid.a) * 0.07;
    }

    // Reflections sit on the outer glass, over the liquid.
    float run = smoothstep(mouth + w * 0.10, mouth + w * 0.30, p.y) *
        smoothstep(base + outer * 0.45, base - outer * 0.55, p.y);
    float key = bell((nx + 0.60) * 9.0) * 0.55;
    key += bell((nx + 0.36) * 22.0) * 0.16;
    float fill = bell((nx - 0.74) * 13.0) * 0.24;
    float lens = bell((length(vec2(p.x, below)) - outer * 0.80) / (w * 0.022)) * smoothstep(0.25, 0.95, below / outer) * 0.30;
    float shine = (key + fill) * run + lens;
    glass.rgb += shine * (1.0 - 0.25 * glass.rgb);
    glass.a = max(glass.a, shine);
    float wall = smoothstep(aa * 1.6, 0.0, abs(dOuter + aa * 1.6));
    glass.rgb += tint * wall * 0.42;
    glass.a = max(glass.a, wall * 0.42);
    color = color + clamp(glass, 0.0, 1.0) * shell;
  }

  // Rolled lip around the mouth.
  vec2 lip = vec2(p.x, (p.y - mouth) / K);
  float ringOut = length(lip * vec2(1.0, 0.90)) - outer * 1.10;
  float ringIn = length(lip) - inner * 0.98;
  float ringAa = aa / K;
  float ring = smoothstep(ringAa, -ringAa, ringOut) *
      smoothstep(-ringAa, ringAa, ringIn);
  if (ring > 0.0) {
    float around = lip.y / outer;
    float gloss = 0.42 + 0.30 * smoothstep(-0.3, 1.0, around) +
        0.45 * bell((p.x / outer + 0.45) * 3.2);
    vec3 lipColor = mix(vec3(0.66, 0.78, 1.0), vec3(1.0), gloss * 0.7) * gloss;
    lipColor = mix(lipColor, uRim.rgb, min(uRim.a, 1.0) * 0.30);
    float alpha = ring * 0.90;
    color = vec4(lipColor * alpha, alpha) + color * (1.0 - alpha);
  }

  fragColor = color;
}
