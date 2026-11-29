---
title: rimlight
weight: 8
cost: 9 samples per pixel
summary: Thin neutral light on glyph edges, with hue preserved and black left alone.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943307/rimlight_lw9dxb.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943306/rimlight-2_yv48ec.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/rimlight.hlsl
---

A Sobel pass on luma, multiplied into the source as
`1 + edge * RIM_STRENGTH`. The lift is neutral, so a glyph keeps its hue and a
black background stays black.

The kernels carry a 1/4 factor, which makes a full black-to-white edge read 1.0.
`RIM_GAIN` then means the same thing at any zoom level.

| Define | Default | Notes |
| --- | --- | --- |
| `RIM_STEP_PX` | `1.0` | Sobel tap distance, CSS pixels |
| `RIM_GAIN` | `0.8` | Sobel magnitude to edge coverage |
| `RIM_STRENGTH` | `0.35` | Lift at full edge coverage |

No `Time` reference: an idle pane does not repaint.
