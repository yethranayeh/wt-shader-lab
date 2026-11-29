---
title: bevel
weight: 7
cost: 5 samples per pixel
summary: One diagonal of each glyph edge catches light, the other falls away.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943302/bevel_zno2i5.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/bevel-2_khjthn.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/bevel.hlsl
---

Luma is sampled left, right, up and down. The diagonal difference `gx - gy`
decides which way the edge faces, and the result multiplies the source, so the
palette is untouched and black cannot lift.

`BEVEL_CLAMP` bounds the bias at 30%, which is what turns the raw two-pixel
difference into a readable edge.

| Define | Default | Notes |
| --- | --- | --- |
| `BEVEL_STEP_PX` | `1.0` | Difference span, CSS pixels |
| `BEVEL_GAIN` | `1.5` | Diagonal gradient to shade |
| `BEVEL_CLAMP` | `0.30` | Maximum light or dark bias |

No `Time` reference: an idle pane does not repaint.
