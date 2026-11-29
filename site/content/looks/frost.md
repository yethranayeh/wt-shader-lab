---
title: frost
weight: 11
cost: 1 sample per pixel
summary: The pane edges fog over, like glass that has gone cold.
poster: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943306/frost_ndzgd4.png
poster_scrolled: https://res.cloudinary.com/drwbqceye/image/upload/w_1600,f_auto,q_auto/v1795943305/frost-2_ygh9ri.png
media_caption: the test card, from the top
media_caption_scrolled: the same pane, scrolled to the token table
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/frost.hlsl
---

A band at the pane edges, hashed in 2 px blocks so the ice looks uneven rather
than like sensor noise. The haze pulls toward a cold blue-white, and the edges
sit slightly darker than the centre.

| Define | Default | Notes |
| --- | --- | --- |
| `FROST_EDGE` | `0.18` | Band width, in uv |
| `FROST_TINT` | `float3(0.85, 0.90, 0.95)` | Cold blue-white haze |
| `FROST_MIX` | `0.5` | How far the haze pulls toward the tint |
| `FROST_EDGE_DIM` | `0.88` | Edge brightness relative to the centre |

No `Time` reference: an idle pane does not repaint.
