---
title: halation
weight: 14
cost: 17 samples per pixel
summary: A warm film halo around bright glyphs, with the tint confined to the halo.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943305/halation_hvzhgo.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943305/halation-2_a5wz7y.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/halation.hlsl
---

Four axes at 45 degrees, sampled at a near ring and a far ring, then weighted
and screen-blended as a fixed warm orange. The gate runs before the blur, so a
thin bright stroke still reaches the kernel after dilution.

The tint lands only in the halo. Glyph pixels keep their own colour; a bright
glyph gains light around it rather than changing hue.

| Define | Default | Notes |
| --- | --- | --- |
| `HALO_THRESH` | `0.45` | Peak-channel gate; dim palette entries stay dark |
| `HALO_INNER` | `2.0` | Near ring radius, CSS pixels |
| `HALO_OUTER` | `5.0` | Far ring radius, CSS pixels |
| `HALO_W_INNER` | `0.3333333` | Near-ring weight |
| `HALO_W_OUTER` | `0.1666667` | Far-ring weight |
| `HALO_NORM` | `0.25` | The sixteen ring weights sum to 4.0 |
| `HALO_GAIN` | `0.45` | Halo strength after the blur dilutes it |

No `Time` reference: an idle pane does not repaint.
