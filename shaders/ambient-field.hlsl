// SPDX-FileCopyrightText: 2025 xxidbr9
// SPDX-FileCopyrightText: 2026 Alper Halil
// SPDX-License-Identifier: CC-BY-NC-SA-3.0
//
// Derived from "Balatro Background Shaders" by xxidbr9
// (https://www.shadertoy.com/view/XXtBRr), after the original effect in
// Balatro by localthunk. This file is not covered by the repository's MIT
// licence; see NOTICE.md and LICENSES/CC-BY-NC-SA-3.0.txt.
//
// Ambient Field: a slow liquid marble that lives only in the empty background.
// Confined by a luma mask so no glyph pixel is ever recoloured.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE          1     // 0 = no Time reference, idle pane never repaints
#define FIELD_PIXEL      560.0 // colour-block size; larger = chunkier marble
#define FIELD_SPIN       -2.0  // static rotation of the polar field
#define FIELD_SPIN_EASE  1.0
#define FIELD_SPIN_AMT   0.25
#define FIELD_SPEED      2.0   // warp animation rate
#define FIELD_CONTRAST   3.5
#define FIELD_LIGHT      0.4
#define FIELD_C1         float3(0.10, 0.16, 0.35)  // indigo band
#define FIELD_C2         float3(0.02, 0.22, 0.26)  // teal band
#define FIELD_C3         float3(0.01, 0.02, 0.04)  // near-black band
#define FIELD_STRENGTH   0.55  // how loud the field is in the background
#define FIELD_MASK_LO    0.02  // luma below this is pure background
#define FIELD_MASK_HI    0.22

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float lum(float3 c) {
  return dot(c, float3(0.299, 0.587, 0.114));
}

// Returns the banded colour field in roughly 0..0.55, already quantised to
// screen-space blocks so it reads as paint rather than as a smooth gradient.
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

float4 main(PSInput pin) : SV_TARGET {
  float3 color = shaderTexture.Sample(samplerState, pin.uv).rgb;

  float3 f = field(pin.pos.xy);
  float mask = 1.0 - smoothstep(FIELD_MASK_LO, FIELD_MASK_HI, lum(color));

  color += f * (FIELD_STRENGTH * mask);
  return float4(saturate(color), 1.0);
}
