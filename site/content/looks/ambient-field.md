---
title: ambient-field
weight: 23
cost: 1 sample per pixel
summary: A slow liquid marble in the empty background; glyph pixels keep their colour.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943303/ambient-field_hjxglq.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943302/ambient-field-2_mkgpvn.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/ambient-field.hlsl
---

A banded colour field, quantised to screen-space blocks and confined by a luma
mask. At luma `0.02` the field is pure background; by `0.22` it has faded out, so
glyph pixels keep their colour and the field lives only in the empty pane.

The field is a polar spin followed by a five-iteration domain warp and three
colour bands. It is procedural, so the frame costs one texture sample.

| Define | Default | Notes |
| --- | --- | --- |
| `FIELD_PIXEL` | `560.0` | Colour-block size; larger is chunkier |
| `FIELD_SPIN` | `-2.0` | Static rotation of the polar field |
| `FIELD_SPIN_EASE` | `1.0` | Spin easing multiplier |
| `FIELD_SPIN_AMT` | `0.25` | How much the spin varies with radius |
| `FIELD_SPEED` | `2.0` | Warp animation rate |
| `FIELD_CONTRAST` | `3.5` | Band contrast |
| `FIELD_LIGHT` | `0.4` | Light term |
| `FIELD_C1` / `C2` / `C3` | indigo / teal / near-black | The three bands |
| `FIELD_STRENGTH` | `0.55` | How loud the field is in the background |
| `FIELD_MASK_LO` / `HI` | `0.02` / `0.22` | Luma range where the mask fades out |

It samples `Time`, so a pane with the shader loaded redraws continuously.

## Licence

The field derives from "Balatro Background Shaders" by xxidbr9
([Shadertoy XXtBRr](https://www.shadertoy.com/view/XXtBRr)), after the original
effect in Balatro by localthunk. This file is licensed
[CC BY-NC-SA 3.0](https://creativecommons.org/licenses/by-nc-sa/3.0/) and is not
covered by the repository's MIT licence. See
[NOTICE.md](https://github.com/yethranayeh/wt-shader-lab/blob/main/NOTICE.md).
