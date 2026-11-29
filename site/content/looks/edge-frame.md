---
title: edge-frame
weight: 12
cost: 1 sample per pixel
summary: A soft border closes in on the pane, like a viewfinder.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943304/edge-frame_mm2bov.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943304/edge-frame-2_n1dcgk.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/edge-frame.hlsl
---

A border closes in from the pane edges. `EDGE_PX` is the thickness in CSS
pixels; inside the frame the multiplier is exactly 1.0, so text pixels pass
through untouched.

The frame breathes at `PULSE_RATE`, between 85% and 100% of `EDGE_DIM`.

| Define | Default | Notes |
| --- | --- | --- |
| `EDGE_PX` | `18.0` | Frame thickness, CSS pixels |
| `EDGE_DIM` | `0.30` | Brightness of the frame itself |
| `PULSE_RATE` | `1.2` | Breathing speed, radians per second |

It samples `Time`, so a pane with the shader loaded redraws continuously.
