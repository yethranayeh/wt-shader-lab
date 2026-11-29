// SPDX-FileCopyrightText: 2025 xxidbr9
// SPDX-FileCopyrightText: 2026 Alper Halil
// SPDX-License-Identifier: CC-BY-NC-SA-3.0
//
// Derived from "Balatro Background Shaders" by xxidbr9
// (https://www.shadertoy.com/view/XXtBRr), after the original effect in
// Balatro by localthunk. This file is not covered by the repository's MIT
// licence; see NOTICE.md and LICENSES/CC-BY-NC-SA-3.0.txt.
//
// Balatro: the unfocused pane becomes a liquid marble, and the text is the light
// inside it. Unmasked: this one is allowed to take the whole frame. Same field
// as ambient-field.hlsl, driven differently: there the field hides under the
// glyphs, here the glyphs modulate it.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE          1     // 0 = no Time reference, idle pane never repaints
#define FIELD_PIXEL      520.0 // colour-block size; larger = chunkier marble
#define FIELD_SPIN       -2.0
#define FIELD_SPIN_EASE  1.0
#define FIELD_SPIN_AMT   0.25
#define FIELD_SPEED      2.0
#define FIELD_CONTRAST   3.5
#define FIELD_LIGHT      0.4
#define FIELD_C1         float3(0.87, 0.27, 0.23)  // Balatro red
#define FIELD_C2         float3(0.00, 0.42, 0.71)  // Balatro blue
#define FIELD_C3         float3(0.09, 0.14, 0.15)  // Balatro slate
#define BALATRO_GAIN     1.35  // field strength
#define BALATRO_TEXT     1.30  // how much the glyphs lift the field
#define BALATRO_FLOOR    0.16  // field level where the frame is black
#define BALATRO_MIX      0.88  // 1.0 = discard the frame entirely
#define BALATRO_KEEP     0.35  // residual frame colour under the mix
#define BALATRO_WARP     5.0   // liquid lens: frame displacement in physical pixels

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float lum(float3 c) {
  return dot(c, float3(0.299, 0.587, 0.114));
}

float3 field(float2 pix) {
  float  diag = length(Resolution);
  float  block = diag / FIELD_PIXEL;

  float2 p = (floor(pix / block) * block - 0.5 * Resolution) / diag;

  float r = length(p);
  float angle = atan2(p.y, p.x) + FIELD_SPIN * FIELD_SPIN_EASE * 0.2 + 302.2
              - FIELD_SPIN_EASE * 20.0 * (FIELD_SPIN_AMT * r + (1.0 - FIELD_SPIN_AMT));

  float2 mid = (Resolution / diag) * 0.5;
  p = float2(r * cos(angle) + mid.x, r * sin(angle) + mid.y) - mid;

  p *= 30.0;

  float t = Time * FIELD_SPEED;
  float2 p2 = float2(p.x + p.y, p.x + p.y);

  [unroll]
  for (int i = 0; i < 5; i++) {
    p2 += sin(max(p.x, p.y)) + p;
    p += 0.5 * float2(cos(5.1123314 + 0.353 * p2.y + t * 0.131121),
                      sin(p2.x - 0.113 * t));
    p -= 1.0 * cos(p.x + p.y) - 1.0 * sin(p.x * 0.711 - p.y);
  }

  float cm = 0.25 * FIELD_CONTRAST + 0.5 * FIELD_SPIN_AMT + 1.2;
  float pr = min(2.0, max(0.0, length(p) * 0.035 * cm));

  float c1 = max(0.0, 1.0 - cm * abs(1.0 - pr));
  float c2 = max(0.0, 1.0 - cm * abs(pr));
  float c3 = 1.0 - min(1.0, c1 + c2);

  float light = (FIELD_LIGHT - 0.2) * max(c1 * 5.0 - 4.0, 0.0)
              + FIELD_LIGHT * max(c2 * 5.0 - 4.0, 0.0);

  return (0.3 / FIELD_CONTRAST) * FIELD_C1
       + (1.0 - 0.3 / FIELD_CONTRAST) * (FIELD_C1 * c1 + FIELD_C2 * c2 + FIELD_C3 * c3)
       + light;
}

// Liquid lens. Built on the same polar axis and the same clock as the colour
// field, so the glyphs ride the marble instead of sliding over an unrelated
// grid: orbit follows the spin, breathe follows the domain warp.
float2 warp(float2 uv) {
  float2 q = (uv - 0.5) * float2(Resolution.x / Resolution.y, 1.0);
  float  r = length(q);
  float2 dir = q / max(r, 1e-3);
  float  t = Time * FIELD_SPEED;

  float orbit   = 0.55 + 0.45 * sin(r * 16.0 - t * 0.13);
  float breathe = sin(r * 22.0 - t * 0.11);

  return (float2(-dir.y, dir.x) * orbit + dir * breathe * 0.6) * BALATRO_WARP;
}

float4 main(PSInput pin) : SV_TARGET {
  float2 uv = saturate(pin.uv + warp(pin.uv) / Resolution);
  float3 color = shaderTexture.Sample(samplerState, uv).rgb;

  float3 f = field(pin.pos.xy) * BALATRO_GAIN;
  float  y = lum(color);

  float3 ink = f * (BALATRO_FLOOR + BALATRO_TEXT * y);
  float3 outc = lerp(color * BALATRO_KEEP, ink, BALATRO_MIX);

  return float4(saturate(outc), 1.0);
}
