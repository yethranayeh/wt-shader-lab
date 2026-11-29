// Bevel: one diagonal of each glyph edge catches light, the other falls away.
// Purely multiplicative, so the palette is untouched and black cannot lift.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE       0      // 0 = no Time reference, idle pane never repaints
#define BEVEL_STEP_PX 1.0    // difference span, CSS pixels
#define BEVEL_GAIN    1.5    // diagonal gradient -> shade (0.5 was invisible)
#define BEVEL_CLAMP   0.30   // maximum light/dark bias

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float lum(float3 c) { return dot(c, float3(0.299, 0.587, 0.114)); }

// No 1/2h normalisation on the difference: the clamp is what shapes the effect,
// and a normalised derivative across two pixels would never reach it.
float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 px = BEVEL_STEP_PX * Scale / Resolution;

  float lL = lum(shaderTexture.Sample(samplerState, pin.uv - float2(px.x, 0.0)).rgb);
  float lR = lum(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, 0.0)).rgb);
  float lU = lum(shaderTexture.Sample(samplerState, pin.uv - float2(0.0, px.y)).rgb);
  float lD = lum(shaderTexture.Sample(samplerState, pin.uv + float2(0.0, px.y)).rgb);

  float gx = lR - lL;
  float gy = lD - lU;
  float shade = clamp((gx - gy) * BEVEL_GAIN, -BEVEL_CLAMP, BEVEL_CLAMP);

  color.rgb *= 1.0 + shade;

  return float4(saturate(color.rgb), 1.0);
}
