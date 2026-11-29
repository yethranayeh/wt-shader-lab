---
title: standby
weight: 17
cost: 1 sample per pixel
summary: E-ink, with hard contrast and a dithered grey.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/standby_r0rlwq.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/standby-2_uxxe0p.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/standby.hlsl
---

Desaturate toward Rec.709 luma, stretch contrast around mid grey, then add a 4x4
Bayer threshold. The ordering is what makes a flat grey read as paper instead
of noise; the amplitude only sets how coarse the paper looks.

`STANDBY_DIM 0.78` puts the pane behind the focused one.

| Define | Default | Notes |
| --- | --- | --- |
| `DESAT` | `0.85` | How far colour is pulled toward luma |
| `CONTRAST` | `1.25` | Slope around mid grey |
| `BAYER_AMP` | `0.03` | Dither amplitude, in linear steps |
| `STANDBY_DIM` | `0.78` | Overall brightness |

No `Time` reference: an idle pane does not repaint.
