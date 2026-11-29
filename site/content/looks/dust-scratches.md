---
title: dust-scratches
weight: 21
cost: 1 sample per pixel
summary: A worn projector gate, with stepped weave, dust and a scratch.
video: https://res.cloudinary.com/drwbqceye/video/upload/v1795943311/dust-scratches_jytwxu.mp4
poster: https://res.cloudinary.com/drwbqceye/video/upload/so_2,w_1600,q_auto/v1795943311/dust-scratches_jytwxu.jpg
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/dust-scratches.hlsl
---

The pane is shown through a worn projector gate. The frame index is quantised to
6 Hz, so the weave snaps from one position to the next instead of drifting like
a sine.

Dust is a 2x2 block in about a thousand; one scratch re-rolls twice a second and
fades over the first 40% of each slot. The weave moves the frame itself, so this
one alters content as well as light.

| Define | Default | Notes |
| --- | --- | --- |
| `WEAVE_FPS` | `6.0` | Gate jitter steps per second |
| `WEAVE_PX` | `1.0` | Peak travel, physical pixels |
| `DUST_THRESH` | `0.999` | One 2x2 block in about a thousand carries a mote |
| `DUST_AMP` | `0.06` | Mote brightness, in frame units |
| `SCRATCH_W` | `0.0006` | Scratch half-width, in uv |
| `SCRATCH_AMP` | `0.10` | Scratch brightness, in frame units |
| `DAMAGE_HZ` | `0.5` | Dust and scratches re-roll twice a second |

It samples `Time`, so a pane with the shader loaded redraws continuously.
