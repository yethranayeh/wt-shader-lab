// Tired Backlight: an old panel, unevenly lit and refreshing slowly.
// Scanlines, a rolling refresh bar and a left-to-right sag. No desaturation,
// which is what keeps it distinct from cold-storage.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE      1      // 1 = samples Time, so the pane repaints while visible
#define DIM          0.80   // overall brightness
#define VIG          0.25   // corner falloff
#define SCAN_PERIOD  3.0    // stripe period, physical pixels
#define SCAN         0.15   // stripe depth; 0.04 was below the visible threshold
#define SAG          0.08   // right-hand falloff: the lamp sits on the left
#define BAR_SPEED    0.06   // refresh bar travel, screen-heights per second
#define BAR_WIDTH    0.10   // half-height of the refresh bar, in uv
#define BAR_GAIN     0.10   // refresh bar lift
#define BREATH_RATE  0.7    // breathing speed, radians per second

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  // One dark line in three, not one in two: visible as a scanline without
  // slicing every glyph in half.
  float phase = frac(pin.pos.y / SCAN_PERIOD);
  float scan = 1.0 - SCAN * (1.0 - step(1.0 / SCAN_PERIOD, phase));

  // 0 at the centre, 1 at the edge midpoint, 2 at the corners.
  float2 d = abs(pin.uv - 0.5) * 2.0;
  float vig = 1.0 - VIG * (d.x * d.x + d.y * d.y) * 0.5;

  // The refresh bar is what sells "this panel is being driven, badly".
  float barY = frac(Time * BAR_SPEED);
  float bar = 1.0 + BAR_GAIN * smoothstep(BAR_WIDTH, 0.0, abs(pin.uv.y - barY));

  float sag = 1.0 - SAG * pin.uv.x;
  float breath = 0.94 + 0.06 * sin(Time * BREATH_RATE);

  color.rgb *= DIM * vig * scan * bar * sag * breath;
  return float4(saturate(color.rgb), 1.0);
}
