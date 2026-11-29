// Halation: warm film halo around bright glyphs.
// The tint lives in the halo only; glyph pixels are never recoloured.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE      0          // 0 = no Time reference, idle pane never repaints
#define HALO_THRESH  0.45       // peak-channel gate: dim palette entries stay dark
#define HALO_INNER   2.0        // near ring radius, CSS pixels
#define HALO_OUTER   5.0        // far ring radius, CSS pixels
#define HALO_W_INNER 0.3333333  // 1 / (1 + 2 px)
#define HALO_W_OUTER 0.1666667  // 1 / (1 + 5 px)
#define HALO_NORM    0.25       // the sixteen ring weights sum to 4.0
#define HALO_GAIN    0.45       // halo strength after the blur dilutes it

static const float3 HALO_TINT = float3(1.0, 0.62, 0.32);  // warm film orange

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

// Four axes at 45 degrees cover all eight directions once both signs are used.
static const float2 haloDirs[4] = {
  float2(1.0, 0.0),
  float2(0.70710678, 0.70710678),
  float2(0.0, 1.0),
  float2(-0.70710678, 0.70710678)
};

float peak(float3 c) {
  return max(max(c.r, c.g), c.b);
}

// Gate before the blur. A thin stroke loses most of its brightness to a wide
// kernel, so gating afterwards would erase exactly the highlights that halo.
float3 halationSource(float3 c) {
  float t = saturate((peak(c) - HALO_THRESH) / max(1.0 - HALO_THRESH, 1e-4));
  return c * t;
}

float3 haloField(float2 uv) {
  float2 px = Scale / Resolution;

  float3 sum = 0;
  [unroll]
  for (int i = 0; i < 4; i++) {
    float2 d = haloDirs[i] * px;
    sum += halationSource(shaderTexture.Sample(samplerState, uv + d * HALO_INNER).rgb) * HALO_W_INNER;
    sum += halationSource(shaderTexture.Sample(samplerState, uv - d * HALO_INNER).rgb) * HALO_W_INNER;
    sum += halationSource(shaderTexture.Sample(samplerState, uv + d * HALO_OUTER).rgb) * HALO_W_OUTER;
    sum += halationSource(shaderTexture.Sample(samplerState, uv - d * HALO_OUTER).rgb) * HALO_W_OUTER;
  }

  return sum * HALO_NORM;
}

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  // Halation is light scattered back through the film's red layer, so the tint
  // is fixed and does not follow the glyph's hue.
  float3 halo = saturate(HALO_TINT * haloField(pin.uv) * HALO_GAIN);
  color.rgb = 1 - (1 - color.rgb) * (1 - halo);

  return float4(saturate(color.rgb), 1.0);
}
