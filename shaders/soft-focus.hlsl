// Soft Focus: the pane sits slightly out of focus.
// Five taps, no Time reference, so an idle pane never repaints.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE     0     // 0 = no Time reference, idle pane never repaints
#define RADIUS_PX   1.2   // tap offset, in CSS pixels
#define CENTER_W    0.36  // weight of the straight sample
#define DIAG_W      0.16  // weight of each of the four diagonal taps
#define SOFT_DIM    0.72  // brightness scale, so the pane stays behind the focused one

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float4 main(PSInput pin) : SV_TARGET {
  float2 px = Scale / Resolution;
  float2 o = px * RADIUS_PX;

  // Quincunx: the centre plus the four diagonals. The weights sum to 1.0, so a
  // flat region keeps its brightness and only edges are softened.
  float4 color = shaderTexture.Sample(samplerState, pin.uv) * CENTER_W;
  color += shaderTexture.Sample(samplerState, pin.uv + float2( o.x,  o.y)) * DIAG_W;
  color += shaderTexture.Sample(samplerState, pin.uv + float2(-o.x,  o.y)) * DIAG_W;
  color += shaderTexture.Sample(samplerState, pin.uv + float2( o.x, -o.y)) * DIAG_W;
  color += shaderTexture.Sample(samplerState, pin.uv + float2(-o.x, -o.y)) * DIAG_W;

  color.rgb *= SOFT_DIM;

  return float4(saturate(color.rgb), 1.0);
}
