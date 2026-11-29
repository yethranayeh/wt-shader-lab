---
title: downglow
weight: 13
cost: 9 samples per pixel
summary: Bright glyphs spill light onto the rows below them, never above.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943303/downglow_ide9nk.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943303/downglow-2_yeyzob.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/downglow.hlsl
---

Eight taps below the sample, each gated on peak channel before weighting, then
screen-blended in the glyph's own hue. The spill has a direction: it lands on
the rows below a glyph and never back on the glyph that emitted it.

The gate is peak channel rather than luma. Blue `#000080` has a peak of 0.50 and
a luma low enough that a luma test would drop it.

| Define | Default | Notes |
| --- | --- | --- |
| `GLOW_PX` | `7.0` | Spill height, CSS pixels |
| `GLOW_TAPS` | `8` | Samples down the spill |
| `GLOW_THRESH` | `0.30` | Peak value a pixel must exceed to emit |
| `GLOW_GAIN` | `1.10` | Screen-blend strength |
| `GLOW_FALLOFF` | `2.4` | Exponential decay along the run |

No `Time` reference: an idle pane does not repaint.
