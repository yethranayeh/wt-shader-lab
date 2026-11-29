---
title: tired-backlight
weight: 19
cost: 1 sample per pixel
summary: An old panel, unevenly lit, with scanlines and a rolling refresh bar.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/tired-backlight_q2y4uy.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943308/tired-backlight-2_aq5mx9.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/tired-backlight.hlsl
---

One dark line in three, a corner falloff, and a left-to-right sag: the lamp sits
on the left. A refresh bar crosses the pane at `BAR_SPEED 0.06`, about 17
seconds per screen height, and a breath moves the whole panel.

No desaturation. Colour is left intact.

| Define | Default | Notes |
| --- | --- | --- |
| `DIM` | `0.80` | Overall brightness |
| `VIG` | `0.25` | Corner falloff |
| `SCAN_PERIOD` | `3.0` | Stripe period, physical pixels |
| `SCAN` | `0.15` | Stripe depth |
| `SAG` | `0.08` | Right-hand falloff |
| `BAR_SPEED` | `0.06` | Refresh bar travel, screen heights per second |
| `BAR_WIDTH` | `0.10` | Half-height of the refresh bar, in uv |
| `BAR_GAIN` | `0.10` | Refresh bar lift |
| `BREATH_RATE` | `0.7` | Breathing speed, radians per second |

It samples `Time`, so a pane with the shader loaded redraws continuously.
