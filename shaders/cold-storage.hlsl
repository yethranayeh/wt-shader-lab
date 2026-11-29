// Cold Storage: the pane has been in the archive a while. Desaturated, dim, and
// the noise field re-rolls at 2 Hz — slow enough to read as a stale sensor.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE     1                          // 1 = samples Time, so the pane repaints while visible
#define DESAT       0.45                       // pull toward luma
#define DIM         0.58                       // overall brightness
#define VIG         0.35                       // corner falloff
#define FLICKER     0.05                       // amplitude of the stale-sensor noise
#define BREATH_RATE 0.35                       // breathing speed, radians per second
#define LUMA        float3(0.2126, 0.7152, 0.0722)  // Rec.709 weights

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float hash21(float2 p) {
  p = frac(p * float2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return frac(p.x * p.y);
}

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float luma = dot(color.rgb, LUMA);
  color.rgb = lerp(color.rgb, luma.xxx, DESAT);

  // 0 at the centre, 1 at the corners.
  float2 d = (pin.uv - 0.5) * 2.0;
  float vig = 1.0 - VIG * dot(d, d) * 0.5;
  float breath = 0.96 + 0.04 * sin(Time * BREATH_RATE);

  // Re-rolled at 2 Hz, not per frame: the field must look sampled, not noisy.
  float n = hash21(floor(pin.pos.xy) + floor(Time * 2.0) * 13.0);
  float flicker = (1.0 - FLICKER) + FLICKER * n;

  color.rgb *= DIM * vig * breath * flicker;

  return float4(saturate(color.rgb), 1.0);
}
