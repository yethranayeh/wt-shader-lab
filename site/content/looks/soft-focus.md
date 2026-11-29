---
title: soft-focus
weight: 10
cost: 5 samples per pixel
summary: The pane sits slightly out of focus, a quincunx blur with a dim.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/soft-focus_mwf1vd.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943307/soft-focus-2_jqb9k0.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/soft-focus.hlsl
---

The centre sample plus four diagonal taps, a quincunx. The weights sum to 1.0,
so a flat region keeps its brightness and only edges soften.

`SOFT_DIM 0.72` puts the pane behind the one with focus. The tap offset is in
CSS pixels, so the blur keeps its size across display scaling.

| Define | Default | Notes |
| --- | --- | --- |
| `RADIUS_PX` | `1.2` | Tap offset, CSS pixels |
| `CENTER_W` | `0.36` | Weight of the straight sample |
| `DIAG_W` | `0.16` | Weight of each diagonal tap |
| `SOFT_DIM` | `0.72` | Brightness scale |

No `Time` reference: an idle pane does not repaint.
