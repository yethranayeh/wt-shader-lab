// Ambient Drift: a soft lamp moving behind the pane.
// Dimming alone is invisible on a black background — there is nothing to compare
// against — so the light is added to the background as well as the glyphs.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE      1      // 1 = samples Time, so the pane repaints while visible
#define LAMP_RADIUS  0.55   // reach of the hotspot, in screen heights
#define LAMP_BG      0.05   // light added where the background is black
#define LAMP_TEXT    0.16   // extra lift on glyphs inside the hotspot
#define DIM          0.82   // overall brightness
#define DRIFT_X      0.15   // horizontal travel, radians per second
#define DRIFT_Y      0.12   // vertical travel, radians per second

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float4 main(PSInput pin) : SV_TARGET {
  float4 color = shaderTexture.Sample(samplerState, pin.uv);

  float2 centre = float2(0.5 + 0.30 * sin(Time * DRIFT_X),
                         0.5 + 0.24 * cos(Time * DRIFT_Y));

  // Aspect-corrected so the pool stays round on a wide pane.
  float2 d = (pin.uv - centre) * float2(Resolution.x / Resolution.y, 1.0);
  float lamp = exp(-dot(d, d) / (LAMP_RADIUS * LAMP_RADIUS));

  color.rgb *= DIM;
  color.rgb += lamp * (LAMP_BG + LAMP_TEXT * dot(color.rgb, float3(0.299, 0.587, 0.114)));

  return float4(saturate(color.rgb), 1.0);
}
