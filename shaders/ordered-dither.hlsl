// Ordered dither: 4x4 Bayer noise, confined to near-black pixels so glyphs are
// untouched. The pattern is locked to physical pixels, so it cannot swim.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE     0       // 0 = no Time reference, idle pane never repaints
#define DITHER_AMP  0.06    // full dither span; 0.018 was two 8-bit levels
#define DARK_CUT    0.18    // luma at which the dither has faded out

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float lum(float3 c) { return dot(c, float3(0.299, 0.587, 0.114)); }

// Bayer 4x4, values 0..15 row-major, normalised at the index site.
static const float bayer4[16] = {
   0,  8,  2, 10,
  12,  4, 14,  6,
   3, 11,  1,  9,
  15,  7, 13,  5,
};

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  int2 ip = int2(pin.pos.xy) & 3;
  float bayer = bayer4[ip.y * 4 + ip.x] / 16.0;

  // The negative half of the noise clips against black, so the background lifts
  // by about half the amplitude. That lift is what breaks the banding.
  float mask = 1.0 - smoothstep(0.0, DARK_CUT, lum(color.rgb));
  color.rgb += (bayer - 0.5) * DITHER_AMP * mask;

  return float4(saturate(color.rgb), 1.0);
}
