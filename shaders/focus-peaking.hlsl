// Focus peaking: aa-style accent on the sharpest glyph edges, additive so it
// reads as a highlight rather than a recolour. Nothing moves on an idle pane.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE       0      // 0 = no Time reference, idle pane never repaints
#define PEAK_STEP_PX  1.0    // Sobel tap distance, CSS pixels
#define PEAK_LO       0.18   // magnitude where the accent starts
#define PEAK_HI       0.45   // magnitude where the accent is full
#define PEAK_STRENGTH 0.20   // alpha of the accent over the glyph

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

static const float3 PEAK_ACCENT = float3(0.55, 0.85, 1.0);  // pale console cyan

// Peak channel, not luma. The dark palette slots are the point: #800000 sits at
// peak 0.5 but luma 0.15, so a luma Sobel would never reach PEAK_LO on dark red.
float peak(float3 c) { return max(max(c.r, c.g), c.b); }

// Kernels carry a 1/4 factor: magnitude is then a channel step per pixel, which
// keeps PEAK_LO and PEAK_HI tied to contrast rather than to zoom level.
float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 px = PEAK_STEP_PX * Scale / Resolution;

  float l00 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, -px.y)).rgb);
  float l10 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(0.0, -px.y)).rgb);
  float l20 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, -px.y)).rgb);
  float l01 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, 0.0)).rgb);
  float l21 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, 0.0)).rgb);
  float l02 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(-px.x, px.y)).rgb);
  float l12 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(0.0, px.y)).rgb);
  float l22 = peak(shaderTexture.Sample(samplerState, pin.uv + float2(px.x, px.y)).rgb);

  float gx = (l20 + 2.0 * l21 + l22 - l00 - 2.0 * l01 - l02) * 0.25;
  float gy = (l02 + 2.0 * l12 + l22 - l00 - 2.0 * l10 - l20) * 0.25;

  float mag = length(float2(gx, gy));
  float edge = smoothstep(PEAK_LO, PEAK_HI, mag);

  color.rgb += edge * PEAK_ACCENT * PEAK_STRENGTH;

  return float4(saturate(color.rgb), 1.0);
}
