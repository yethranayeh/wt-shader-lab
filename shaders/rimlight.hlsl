// Rimlight: thin neutral light on glyph edges.
// Sobel magnitude is multiplied into the source, so hue is exact and black stays black.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE      0      // 0 = no Time reference, idle pane never repaints
#define RIM_STEP_PX  1.0    // Sobel tap distance, CSS pixels
#define RIM_GAIN     0.8    // Sobel magnitude -> edge coverage
#define RIM_STRENGTH 0.35   // lift applied at full edge coverage

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float lum(float3 c) { return dot(c, float3(0.299, 0.587, 0.114)); }

// Kernels carry a 1/4 factor, so magnitude is a luma step per pixel: a full
// black-to-white edge reads 1.0 and RIM_GAIN keeps the same meaning at any zoom.
float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 px = RIM_STEP_PX * Scale / Resolution;

  float l00 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, -px.y)).rgb);
  float l10 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(0.0, -px.y)).rgb);
  float l20 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, -px.y)).rgb);
  float l01 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, 0.0)).rgb);
  float l21 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, 0.0)).rgb);
  float l02 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, px.y)).rgb);
  float l12 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(0.0, px.y)).rgb);
  float l22 = lum(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, px.y)).rgb);

  float gx = (l20 + 2.0 * l21 + l22 - l00 - 2.0 * l01 - l02) * 0.25;
  float gy = (l02 + 2.0 * l12 + l22 - l00 - 2.0 * l10 - l20) * 0.25;

  float mag = length(float2(gx, gy));
  float edge = saturate(mag * RIM_GAIN);

  color.rgb *= 1.0 + edge * RIM_STRENGTH;

  return float4(saturate(color.rgb), 1.0);
}
