---
title: clarity
weight: 6
cost: 5 samples per pixel
summary: Unsharp mask against a four-tap box blur, with no colour shift.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943303/clarity_z62afw.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943302/clarity-2_jqsnvq.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/clarity.hlsl
---

The source minus a four-tap box blur, added back at `CLARITY_GAIN`. Tap
distances are written in CSS pixels and converted with `Scale / Resolution`, so
the mask keeps its size when the pane is scaled by DPI.

The gain is the whole dial. `0.40` is the strong end; `0.15` is the daily value.

| Define | Default | Notes |
| --- | --- | --- |
| `CLARITY_RADIUS_PX` | `1.0` | Blur tap distance, CSS pixels |
| `CLARITY_GAIN` | `0.40` | High-pass amount. `0.15` is subtle |

No `Time` reference: an idle pane does not repaint.
