---
title: focus-peaking
weight: 9
cost: 9 samples per pixel
summary: A pale cyan accent on the sharpest glyph edges, additive rather than a recolour.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943304/focus-peaking_ub1lzx.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943304/focus-peaking-2_pyr9ny.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/focus-peaking.hlsl
---

A Sobel pass on peak channel, gated between `PEAK_LO` and `PEAK_HI` and added as
a pale console cyan. Peak channel rather than luma is what lets dark palette
entries reach the gate: `#800000` sits at peak 0.5 but luma 0.15.

The accent is additive, so it reads as a highlight on top of the glyph rather
than a replacement colour. Nothing moves on an idle pane.

| Define | Default | Notes |
| --- | --- | --- |
| `PEAK_STEP_PX` | `1.0` | Sobel tap distance, CSS pixels |
| `PEAK_LO` | `0.18` | Magnitude where the accent starts |
| `PEAK_HI` | `0.45` | Magnitude where the accent is full |
| `PEAK_STRENGTH` | `0.20` | Alpha of the accent over the glyph |

No `Time` reference: an idle pane does not repaint.
