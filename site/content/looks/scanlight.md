---
title: scanlight
weight: 15
cost: 34 samples per pixel
summary: The house glyph glow with a slow band of extra glow travelling through it.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943307/scanlight_djxdc1.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943307/scanlight-2_w1qbr4.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/scanlight.hlsl
---

The glow from [neon]({{< relref "/looks/neon" >}}) with a band of extra glow
travelling down the pane. The band wraps continuously across the uv seam and
takes about 33 seconds per screen height at `SCAN_SPEED 0.03`.

The glow is 33 samples: one centre tap plus eight offsets in each direction on
both axes. With the base sample, the frame costs 34.

| Define | Default | Notes |
| --- | --- | --- |
| `GLOW_STRENGTH` | `0.80` | Halo opacity |
| `GLOW_THRESHOLD` | `0.40` | Peak value a pixel must exceed to emit |
| `GLOW_GAIN` | `1.40` | Recovers brightness lost to blur dilution |
| `GLOW_STEP_PX` | `2.0` | Spacing between blur taps, physical pixels |
| `SCAN_SPEED` | `0.03` | Band travel, screen heights per second |
| `SCAN_BOOST` | `0.80` | Extra glow inside the band |
| `SCAN_WIDTH` | `0.10` | Band reach from its centre, in uv |
| `ANIMATE` | `1` | `0` removes the band's `Time` reference |

With `ANIMATE 0` the band freezes and the pane stops repainting.
