// Projector: the pane is being shown through a worn gate.
// The weave moves the frame itself, so unlike the light-only looks this one
// really does alter content. Dust and scratches are the supporting act.

Texture2D shaderTexture : register(t0);
SamplerState samplerState : register(s0);

cbuffer PixelShaderSettings : register(b0) {
  float  Time;
  float  Scale;
  float2 Resolution;
  float4 Background;
};

#define ANIMATE      1      // 1 = samples Time, so the pane repaints while visible
#define WEAVE_FPS    6.0    // gate jitter is stepped, not smooth: a projector, not a wobble
#define WEAVE_PX     1.0    // peak horizontal/vertical travel, physical pixels
#define DUST_THRESH  0.999  // one 2x2 block in ~1000 carries a mote
#define DUST_AMP     0.06   // mote brightness, in frame units
#define SCRATCH_W    0.0006 // scratch half-width, in uv
#define SCRATCH_AMP  0.10   // scratch brightness, in frame units
#define DAMAGE_HZ    0.5    // dust and scratches re-roll twice a second

struct PSInput {
  float4 pos : SV_POSITION;
  float2 uv : TEXCOORD0;
};

float hash11(float n) {
  return frac(sin(n * 12.9898) * 43758.5453);
}

float hash21(float2 p) {
  p = frac(p * float2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return frac(p.x * p.y);
}

float4 main(PSInput pin) : SV_TARGET {
  // Gate weave: the frame index is quantised, so the offset snaps like film
  // rather than drifting like a sine.
  float gate = floor(Time * WEAVE_FPS);
  float2 jitter = float2(hash11(gate * 1.7), hash11(gate * 2.3 + 5.0)) - 0.5;
  float2 uv = saturate(pin.uv + jitter * 2.0 * WEAVE_PX / Resolution);

  float4 color = shaderTexture.Sample(samplerState, uv);

  float win = floor(Time * DAMAGE_HZ);
  float fade = saturate(1.0 - frac(Time * DAMAGE_HZ) * 2.5);

  // 2x2 physical-pixel blocks: dust has a size; it is not per-pixel noise.
  float h = hash21(floor(pin.pos.xy * 0.5) + win * 17.0);
  float dust = step(DUST_THRESH, h) * DUST_AMP;

  float sx = hash11(win * 3.1 + 7.0);
  float scratch = 1.0 - smoothstep(0.0, SCRATCH_W, abs(pin.uv.x - sx));

  color.rgb += (dust + scratch * SCRATCH_AMP) * fade;
  return float4(saturate(color.rgb), 1.0);
}
