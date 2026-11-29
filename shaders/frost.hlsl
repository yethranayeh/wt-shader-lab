// Frost: the pane edges fog over, like glass that has gone cold.
// No Time reference, so an idle pane never repaints.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE         0                          // 0 = no Time reference, idle pane never repaints
#define FROST_EDGE      0.18                       // band width, in uv
#define FROST_TINT      float3(0.85, 0.90, 0.95)   // cold blue-white haze
#define FROST_MIX       0.5                        // how far the haze pulls toward the tint
#define FROST_EDGE_DIM  0.88                       // edges sit darker than the centre

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

// Cheap 2D -> 1D hash in [0, 1). Keyed to the pixel grid, so the frost is fixed.
float hash21(float2 p) {
  p = frac(p * float2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return frac(p.x * p.y);
}

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 d = min(pin.uv, 1.0 - pin.uv);
  float edge = 1.0 - smoothstep(0.0, FROST_EDGE, min(d.x, d.y));

  // Hashed in 2 px blocks: uneven ice, not sensor noise.
  float n = hash21(floor(pin.pos.xy * 0.5));
  float frost = edge * (0.6 + 0.4 * n);

  color.rgb = lerp(color.rgb, FROST_TINT, frost * FROST_MIX);
  color.rgb *= lerp(1.0, FROST_EDGE_DIM, edge);

  return float4(saturate(color.rgb), 1.0);
}
