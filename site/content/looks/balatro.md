---
title: balatro
weight: 24
cost: 1 sample per pixel
summary: The pane becomes a liquid marble, and the text is the light inside it.
poster: https://res.cloudinary.com/drwbqceye/video/upload/so_5,w_1600,q_auto/v1795943306/balatro_bwdfqd.jpg
video: https://res.cloudinary.com/drwbqceye/video/upload/v1795943306/balatro_bwdfqd.mp4
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943302/balatro-2_xizpjw.png
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/balatro.hlsl
---

The same banded field as [ambient-field]({{< relref "/looks/ambient-field" >}}),
unmasked. `BALATRO_MIX 0.88` discards most of the frame colour, `BALATRO_KEEP
0.35` leaves a residual underneath, and `BALATRO_FLOOR 0.16` keeps the black
areas from going fully black.

Glyph luma multiplies into the field at `BALATRO_TEXT 1.30`, so text reads as
light inside the marble. A liquid lens displaces the frame by up to 5 physical
pixels on the same clock as the field, so the glyphs ride the marble.

| Define | Default | Notes |
| --- | --- | --- |
| `FIELD_PIXEL` | `520.0` | Colour-block size; larger is chunkier |
| `FIELD_SPIN` | `-2.0` | Static rotation of the polar field |
| `FIELD_SPIN_EASE` | `1.0` | Spin easing multiplier |
| `FIELD_SPIN_AMT` | `0.25` | How much the spin varies with radius |
| `FIELD_SPEED` | `2.0` | Warp animation rate |
| `FIELD_CONTRAST` | `3.5` | Band contrast |
| `FIELD_LIGHT` | `0.4` | Light term |
| `FIELD_C1` / `C2` / `C3` | Balatro red / blue / slate | The three bands |
| `BALATRO_GAIN` | `1.35` | Field strength |
| `BALATRO_TEXT` | `1.30` | How much the glyphs lift the field |
| `BALATRO_FLOOR` | `0.16` | Field level where the frame is black |
| `BALATRO_MIX` | `0.88` | `1.0` discards the frame entirely |
| `BALATRO_KEEP` | `0.35` | Residual frame colour under the mix |
| `BALATRO_WARP` | `5.0` | Liquid lens displacement, physical pixels |

It samples `Time`, so a pane with the shader loaded redraws continuously.

## Licence

The field derives from "Balatro Background Shaders" by xxidbr9
([Shadertoy XXtBRr](https://www.shadertoy.com/view/XXtBRr)), after the original
effect in Balatro by localthunk. This file is licensed
[CC BY-NC-SA 3.0](https://creativecommons.org/licenses/by-nc-sa/3.0/) and is not
covered by the repository's MIT licence. See
[NOTICE.md](https://github.com/yethranayeh/wt-shader-lab/blob/main/NOTICE.md).
