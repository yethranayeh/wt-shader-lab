---
title: ambient-drift
weight: 22
cost: 1 sample per pixel
summary: A soft lamp drifts behind the pane, lifting the background and the glyphs.
source: https://github.com/yethranayeh/wt-shader-lab/blob/main/shaders/ambient-drift.hlsl
---

A soft lamp moves behind the pane. Dimming alone is invisible on a black
background, so the light is added to the background as well as to the glyphs
inside the hotspot.

The pool is aspect-corrected with `Resolution.x / Resolution.y`, so it stays
round on a wide pane. `DIM 0.82` recedes the pane; the lamp lifts it back.

| Define | Default | Notes |
| --- | --- | --- |
| `LAMP_RADIUS` | `0.55` | Reach of the hotspot, in screen heights |
| `LAMP_BG` | `0.05` | Light added where the background is black |
| `LAMP_TEXT` | `0.16` | Extra lift on glyphs inside the hotspot |
| `DIM` | `0.82` | Overall brightness |
| `DRIFT_X` | `0.15` | Horizontal travel, radians per second |
| `DRIFT_Y` | `0.12` | Vertical travel, radians per second |

It samples `Time`, so a pane with the shader loaded redraws continuously.
