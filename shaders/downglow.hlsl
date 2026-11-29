// Downglow: bright glyphs spill light onto the rows below them, never above.
// Anisotropic on purpose. The pane is a lit panel, not a lens, so the light has
// a direction and the halo can never land back on the glyph that emitted it.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE       0      // 0 = no Time reference, idle pane never repaints
#define GLOW_PX       7.0    // spill height in CSS pixels
#define GLOW_TAPS     8      // samples down the spill
#define GLOW_THRESH   0.30   // peak channel; catches the dark 16-colour palette
#define GLOW_GAIN     1.10   // screen-blend strength
#define GLOW_FALLOFF  2.4    // exponential decay along the run

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float peak(float3 c) {
  return max(c.r, max(c.g, c.b));
}

// Brightness above the threshold, in the glyph's own hue. Blue #000080 has a
// peak of 0.50, so a luma test would drop it while a peak test keeps it.
float3 emit(float3 c) {
  float p = peak(c);
  return c * saturate((p - GLOW_THRESH) / max(p, 1e-4));
}

float4 main(PSInput pin) : SV_TARGET {
  float3 color = shaderTexture.Sample(samplerState, pin.uv).rgb;

  float2 dy = float2(0.0, GLOW_PX * Scale / Resolution.y / GLOW_TAPS);

  float3 glow = 0.0;
  float  wsum = 0.0;
  for (int i = 1; i <= GLOW_TAPS; i++) {
    float w = exp(-GLOW_FALLOFF * (i - 1) / GLOW_TAPS);
    glow += emit(shaderTexture.Sample(samplerState, pin.uv + i * dy).rgb) * w;
    wsum += w;
  }
  glow /= max(wsum, 1e-4);

  color = 1.0 - (1.0 - color) * (1.0 - saturate(glow * GLOW_GAIN));
  return float4(saturate(color), 1.0);
}
