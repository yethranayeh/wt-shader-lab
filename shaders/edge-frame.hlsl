// Edge Frame: a soft border closes in on the pane, like a viewfinder.
// Inside the frame the multiplier is exactly 1.0, so text pixels pass through.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE     1     // 1 = samples Time, so the pane repaints while visible
#define EDGE_PX     18.0  // frame thickness, in CSS pixels (6 was invisible)
#define EDGE_DIM    0.30  // brightness of the frame itself
#define PULSE_RATE  1.2   // breathing speed, radians per second

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 px = Scale * EDGE_PX / Resolution;
  float2 d = min(pin.uv, 1.0 - pin.uv);
  float m = smoothstep(0.0, px.x, d.x) * smoothstep(0.0, px.y, d.y);

  float pulse = 0.85 + 0.15 * sin(Time * PULSE_RATE);
  color.rgb *= lerp(EDGE_DIM * pulse, 1.0, m);

  return float4(saturate(color.rgb), 1.0);
}
