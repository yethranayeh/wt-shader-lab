---
title: paused-tape
weight: 20
cost: 1 sample per pixel
summary: A paused VHS frame, with grain and one slow roll bar.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/paused-tape_swkevl.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943307/paused-tape-2_daplya.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/paused-tape.hlsl
---

Grain and one slow roll bar. The bar crosses the pane in about a minute at
`0.015 uv/s`; `TAPE_DIM` sets the overall level and `TAPE_GRAIN` the noise
amplitude.

The noise uses the same curve as [grain]({{< relref "/looks/grain" >}}), a
roughly normal distribution rather than uniform static.

| Define | Default | Notes |
| --- | --- | --- |
| `TAPE_BAND` | `0.06` | Peak brightness the roll bar adds |
| `TAPE_WIDTH` | `0.012` | Roll bar width, in uv |
| `TAPE_DIM` | `0.76` | Overall brightness |
| `TAPE_GRAIN` | `0.035` | Grain amplitude |

It samples `Time`, so a pane with the shader loaded redraws continuously.
