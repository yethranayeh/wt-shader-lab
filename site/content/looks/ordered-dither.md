---
title: ordered-dither
weight: 16
cost: 1 sample per pixel
summary: A 4x4 Bayer pattern in near-black pixels, locked to the physical grid.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943306/ordered-dither_fxd7nj.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943306/ordered-dither-2_vq2tpz.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/ordered-dither.hlsl
---

A 4x4 Bayer pattern added to near-black pixels only, fading out by `DARK_CUT`
luma. The negative half of the noise clips against black, so the background
lifts by about half the amplitude; that lift is what breaks the banding.

The pattern is indexed by `pin.pos`, so it is locked to physical pixels and
cannot swim when the pane scrolls.

| Define | Default | Notes |
| --- | --- | --- |
| `DITHER_AMP` | `0.06` | Full dither span |
| `DARK_CUT` | `0.18` | Luma at which the dither has faded out |

No `Time` reference: an idle pane does not repaint.
