# Parallax Background System

## Overview

All side-scrolling combat levels use multi-layer parallax scrolling to create depth. Godot's built-in `ParallaxBackground` and `ParallaxLayer` nodes handle the heavy lifting. Each level has 3–5 background layers scrolling at different speeds behind the gameplay layer.

---

## Godot Node Structure

Each side-scrolling level scene uses this node hierarchy:

```
LevelRoot (Node2D)
├── ParallaxBackground
│   ├── SkyLayer (ParallaxLayer)
│   │   └── Sprite2D (sky texture, tiled)
│   ├── FarCityLayer (ParallaxLayer)
│   │   └── Sprite2D (distant skyline, tiled)
│   ├── MidBuildingsLayer (ParallaxLayer)
│   │   └── Sprite2D (mid-distance buildings, tiled)
│   ├── NearBuildingsLayer (ParallaxLayer)
│   │   └── Sprite2D (close storefronts, tiled)
│   └── ForegroundDecoLayer (ParallaxLayer)
│       └── Sprite2D (lamp posts, fences, tiled)
├── TileMapLayer (gameplay platforms)
├── Entities (enemies, pickups, player)
└── Camera2D
```

---

## Layer Configuration

### Motion Scale (Parallax Speed)

Each `ParallaxLayer` has a `motion_scale` property that controls how fast it scrolls relative to the camera. Lower values = further away, scrolls slower.

| Layer | Content | motion_scale | Z-Index |
|-------|---------|-------------|---------|
| Sky | Gradient sky, clouds, moon/sun | (0.0, 0.0) — static | -100 |
| Far City | Distant skyline silhouettes | (0.1, 0.0) | -80 |
| Mid Buildings | Medium-distance buildings, lit windows | (0.3, 0.0) | -60 |
| Near Buildings | Close brick walls, storefronts, signage | (0.6, 0.0) | -40 |
| Foreground Deco | Lamp posts, fences, steam vents | (1.2, 0.0) | +20 |

Notes:
- Y component of `motion_scale` is 0.0 for all layers (no vertical parallax — camera doesn't scroll vertically in most levels).
- Foreground layer uses `motion_scale > 1.0` to create the illusion of objects closer than the gameplay plane.

### Motion Mirroring (Infinite Scroll)

Each `ParallaxLayer` uses `motion_mirroring` to tile seamlessly:

```
motion_mirroring = Vector2(texture_width, 0)
```

Set `motion_mirroring.x` to the width of the layer's texture so it repeats infinitely as the camera scrolls.

---

## Per-Level Parallax Palettes

### Street Level

| Layer | Visual | Colors |
|-------|--------|--------|
| Sky | Orange/purple sunset gradient or night sky with stars | #2A1A3A → #5A2A1A |
| Far City | Manhattan skyline silhouette | Dark blue/black (#0A0A2A) |
| Mid Buildings | Brownstone apartments, lit windows (warm yellow squares) | Brick red (#6B3A3A), window glow (#C8A832) |
| Near Buildings | Brick storefronts with awnings, neon signs, fire escapes | Red brick (#8B3A3A), neon (#D42A2A) |
| Foreground | Street lamps, chain-link fences, steam from grates | Dark iron (#2A2A2A), white steam |

### Cathedral Level

| Layer | Visual | Colors |
|-------|--------|--------|
| Sky | Stained glass color wash (deep blues and purples) | #1A1A4A → #3A1A5A |
| Far City | Tall gothic arches fading into darkness | Dark stone (#1A1A2A) |
| Mid Buildings | Stone pillars, hanging chandeliers (golden glow) | Gray stone (#4A4A5A), gold (#C8A832) |
| Near Buildings | Ornate wall carvings, candelabras, wooden pews | Teal stone (#3A5A5A), wood (#5A3A1A) |
| Foreground | Candle flames, dust particles, hanging incense | Warm orange (#C86A2A), white particles |

### Sewer Level

| Layer | Visual | Colors |
|-------|--------|--------|
| Sky | Solid black (underground) | #000000 |
| Far City | Distant tunnel openings with faint green glow | Black + green (#1A3A1A) |
| Mid Buildings | Large pipes, dripping water, grated walkways | Rust (#5A3A1A), dark metal (#2A2A3A) |
| Near Buildings | Brick tunnel walls, slime streaks, valve wheels | Dark brick (#3A2A1A), slime green (#3A5A1A) |
| Foreground | Dripping water drops, rats, steam jets | Blue drops (#4A6A8A), gray steam |

---

## Implementation Details

### Texture Requirements

- All parallax textures must use **point filtering** (no smoothing) — set in Import tab: Filter = Nearest.
- Textures should tile horizontally. Design them so left edge connects seamlessly to right edge.
- Recommended texture heights: match the viewport height (240px) or slightly taller.
- Recommended texture widths: 320px–640px (wider = less obvious repetition).

### Camera Setup

The `Camera2D` attached to the player drives the parallax system automatically. No custom scrolling code is needed — Godot's `ParallaxBackground` responds to camera movement.

```gdscript
# Camera2D settings for side-scroller levels:
# - Smoothing: enabled, speed 5.0
# - Limit: set to level bounds
# - Drag: horizontal only (vertical locked or limited)
```

### Performance Notes

- Each parallax layer is a single draw call if using one tiled sprite.
- Keep layer count to 5 or fewer per level.
- Use `CanvasLayer` separation only if layers need different shader effects.
- Animated elements (dripping water, candle flames) can use `AnimatedSprite2D` children within the `ParallaxLayer`.

### Sorting Order

Use Z-Index on each `ParallaxLayer` node to control draw order:
- Background layers: negative Z-Index (-100 to -40)
- Gameplay layer (TileMap, entities): Z-Index 0
- Foreground deco: positive Z-Index (+20)

---

## Adding a New Parallax Set

1. Create 3–5 horizontal-tiling textures at 240px height, point-filtered.
2. In the level scene, add a `ParallaxBackground` node.
3. Add a `ParallaxLayer` child for each texture layer.
4. Set `motion_scale` per the table above.
5. Set `motion_mirroring.x` to the texture width.
6. Add a `Sprite2D` child to each layer, assign the texture, enable `Region` if needed.
7. Set Z-Index on each layer for proper draw order.
8. Test by moving the camera — layers should scroll at different speeds.
