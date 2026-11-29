// Standby: the pane drops to e-ink. No colour, hard contrast, dithered grey.
// No Time reference, so an idle pane never repaints.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE     0                          // 0 = no Time reference, idle pane never repaints
#define DESAT       0.85                       // how far colour is pulled toward luma
#define CONTRAST    1.25                       // slope around mid grey
#define BAYER_AMP   0.03                       // dither amplitude, in linear steps
#define STANDBY_DIM 0.78                       // overall brightness
#define LUMA        float3(0.2126, 0.7152, 0.0722)  // Rec.709 weights

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

// 4x4 ordered dither, the classic Bayer pattern. The ordering matters more than
// the amplitude: it is what makes a flat grey read as paper instead of noise.
static const float bayer4x4[16] = {
   0.0,  8.0,  2.0, 10.0,
  12.0,  4.0, 14.0,  6.0,
   3.0, 11.0,  1.0,  9.0,
  15.0,  7.0, 13.0,  5.0,
};

// -1 .. 1, so the caller controls the amplitude with one number.
float bayerThreshold(int2 p) {
  int2 i = p & 3;
  return bayer4x4[i.y * 4 + i.x] * (2.0 / 15.0) - 1.0;
}

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float luma = dot(color.rgb, LUMA);
  color.rgb = lerp(color.rgb, luma.xxx, DESAT);
  color.rgb = saturate((color.rgb - 0.5) * CONTRAST + 0.5);

  color.rgb += BAYER_AMP * bayerThreshold(int2(pin.pos.xy));
  color.rgb *= STANDBY_DIM;

  return float4(saturate(color.rgb), 1.0);
}
