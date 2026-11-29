---
title: cold-storage
weight: 18
cost: 1 sample per pixel
summary: An archived pane, desaturated and dim, with a stale-sensor noise field.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943303/cold-storage_wqkjwp.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943303/cold-storage-2_zcpde1.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/cold-storage.hlsl
---

Desaturated toward Rec.709 luma, dimmed, and vignetted. A noise field re-rolls
at 2 Hz on the physical pixel grid, which is slow enough to read as a stale
sensor rather than per-frame noise.

A breath at `BREATH_RATE` moves the overall level by 4%.

| Define | Default | Notes |
| --- | --- | --- |
| `DESAT` | `0.45` | Pull toward luma |
| `DIM` | `0.58` | Overall brightness |
| `VIG` | `0.35` | Corner falloff |
| `FLICKER` | `0.05` | Amplitude of the stale-sensor noise |
| `BREATH_RATE` | `0.35` | Breathing speed, radians per second |

It samples `Time`, so a pane with the shader loaded redraws continuously.
