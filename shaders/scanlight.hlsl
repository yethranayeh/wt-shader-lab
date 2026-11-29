// Scanlight: the house glyph glow with a slow band of extra glow travelling
// through it. Glow only; nothing else touches the frame.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE        1        // 0 = no Time reference, idle pane never repaints
#define GLOW_STRENGTH  0.80     // opacity of the halo
#define GLOW_THRESHOLD 0.40     // peak value a pixel must exceed to emit
#define GLOW_GAIN      1.40     // compensates for how much the blur dilutes thin strokes
#define GLOW_STEP_PX   2.0      // spacing between blur taps, in physical pixels

#define SCAN_SPEED     0.03     // band travel, screen-heights per second
#define SCAN_BOOST     0.80     // extra glow inside the band
#define SCAN_WIDTH     0.10     // band reach from its centre, in uv

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

// Peak channel, not luma: saturated blues and purples have low luma and
// would never glow, which matters when colour carries meaning.
float peak(float3 c) {
  return max(max(c.r, c.g), c.b);
}

// Threshold before blurring, not after. A thin stroke loses most of its
// brightness to a wide blur, so gating the blurred result hides exactly
// the brightest text.
float3 emit(float3 c) {
  float p = peak(c);
  return c * (max(p - GLOW_THRESHOLD, 0.0) / max(p, 1e-4));
}

// Same tap weights as upstream crt.hlsl; they already sum to 1.
static const float glowWeights[9] = { 0.102, 0.092, 0.081, 0.071, 0.061, 0.051, 0.041, 0.031, 0.021 };

float3 glowField(float2 uv) {
  float2 dx = float2(GLOW_STEP_PX * Scale / Resolution.x, 0);
  float2 dy = float2(0, GLOW_STEP_PX * Scale / Resolution.y);

  float3 h = emit(shaderTexture.Sample(samplerState, uv).rgb) * glowWeights[0];
  float3 v = h;

  for (int i = 1; i < 9; i++) {
    h += emit(shaderTexture.Sample(samplerState, uv + i * dx).rgb) * glowWeights[i];
    h += emit(shaderTexture.Sample(samplerState, uv - i * dx).rgb) * glowWeights[i];
    v += emit(shaderTexture.Sample(samplerState, uv + i * dy).rgb) * glowWeights[i];
    v += emit(shaderTexture.Sample(samplerState, uv - i * dy).rgb) * glowWeights[i];
  }

  return (h + v) * 0.5;
}

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float3 glow = saturate(glowField(pin.uv) * GLOW_GAIN);

  #if ANIMATE
  // The half-offset wrap keeps the band continuous across the uv seam.
  float dist = abs(frac(pin.uv.y - Time * SCAN_SPEED + 0.5) - 0.5);
  glow *= 1.0 + smoothstep(SCAN_WIDTH, 0.0, dist) * SCAN_BOOST;
  #endif

  // Screen blend, as house: light is added without lifting the glyph toward white.
  color.rgb = 1 - (1 - color.rgb) * (1 - glow * GLOW_STRENGTH);

  return float4(saturate(color.rgb), 1.0);
}
