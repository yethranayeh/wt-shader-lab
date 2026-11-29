// Clarity: unsharp mask against a four-tap box blur.
// Averages over CSS pixels, so it holds up when the pane is scaled by DPI.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE           0      // 0 = no Time reference, idle pane never repaints
#define CLARITY_RADIUS_PX 1.0    // blur tap distance, CSS pixels
#define CLARITY_GAIN      0.40   // 0.40 is deliberately strong; 0.15 is the daily value

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 px = CLARITY_RADIUS_PX * Scale / Resolution;

  float3 blur = (
    shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, 0.0)).rgb +
    shaderTexture.Sample(samplerState, pin.uv + float2(px.x, 0.0)).rgb +
    shaderTexture.Sample(samplerState, pin.uv + float2(0.0, -px.y)).rgb +
    shaderTexture.Sample(samplerState, pin.uv + float2(0.0, px.y)).rgb
  ) * 0.25;

  // Gain stays under 0.2 on purpose: the high-pass lands on antialiased stroke
  // edges, where a stronger amount drives #C0C0C0 straight into clipping white.
  color.rgb += (color.rgb - blur) * CLARITY_GAIN;

  return float4(saturate(color.rgb), 1.0);
}
