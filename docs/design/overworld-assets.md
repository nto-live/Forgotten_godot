# Overworld Asset List

## Screen Dimensions

The overworld is an 8×6 grid of screens. Each screen is a large explorable area:

- **Screen size**: 2560×480 pixels (8 native screens wide × 2 native screens tall)
- **Native resolution**: 320×240
- **Total overworld**: 20,480×2,880 pixels (if stitched together)
- **Tile size**: 16×16 pixels
- **Tiles per screen**: 160 wide × 30 tall = 4,800 tiles

The camera shows one 320×240 viewport at a time and scrolls freely within the current screen. When Charlie reaches a screen edge, the view transitions to the adjacent screen.

---

## Background Painting Approach

Each screen's background is a single large painted image (or assembled from modular pieces). Two approaches:

### Option A: Full Screen Paintings
Paint each screen as a single 2560×480 image. Maximum artistic control, unique feel per screen.

### Option B: Modular Tile Sheets + Painted Overlays
Use repeating 16×16 tile sheets for base terrain (roads, sidewalks, building roofs) and paint unique details on top. More efficient for 48 screens.

**Recommended**: Option B for base coverage, with hand-painted hero areas for key screens (POI entrances, landmarks, park, docks).

---

## Base Tile Sheet (16×16 tiles)

These tiles repeat across all screens to form the city fabric. Organized as a tileset/atlas.

| # | Tile Name | Description |
|---|-----------|-------------|
| 1 | `road_h` | Horizontal road surface — dark asphalt with faded center line |
| 2 | `road_v` | Vertical road surface — dark asphalt with vertical center line |
| 3 | `road_intersection` | 4-way intersection with faded crosswalk markings |
| 4 | `road_t_north` | T-intersection, road continues north/east/west |
| 5 | `road_t_south` | T-intersection, road continues south/east/west |
| 6 | `road_t_east` | T-intersection, road continues north/south/east |
| 7 | `road_t_west` | T-intersection, road continues north/south/west |
| 8 | `road_corner_ne` | Road corner turning north-to-east |
| 9 | `road_corner_nw` | Road corner turning north-to-west |
| 10 | `road_corner_se` | Road corner turning south-to-east |
| 11 | `road_corner_sw` | Road corner turning south-to-west |
| 12 | `sidewalk` | Light gray concrete sidewalk |
| 13 | `sidewalk_curb_n` | Sidewalk with curb on north edge |
| 14 | `sidewalk_curb_s` | Sidewalk with curb on south edge |
| 15 | `sidewalk_curb_e` | Sidewalk with curb on east edge |
| 16 | `sidewalk_curb_w` | Sidewalk with curb on west edge |
| 17 | `building_roof_red` | Brick red flat rooftop |
| 18 | `building_roof_brown` | Brown flat rooftop |
| 19 | `building_roof_gray` | Slate gray flat rooftop |
| 20 | `building_roof_dark` | Dark/run-down rooftop |
| 21 | `building_wall_n` | Building north-facing wall edge (top-down perspective hint) |
| 22 | `building_wall_s` | Building south-facing wall edge |
| 23 | `building_wall_e` | Building east-facing wall edge |
| 24 | `building_wall_w` | Building west-facing wall edge |
| 25 | `grass` | Park grass tile — dark green |
| 26 | `grass_flowers` | Grass with small flower details |
| 27 | `dirt_path` | Worn dirt path through park |
| 28 | `water` | Deep navy water with subtle wave pattern |
| 29 | `water_edge_n` | Water meeting land on north side |
| 30 | `water_edge_s` | Water meeting land on south side |
| 31 | `water_edge_e` | Water meeting land on east side |
| 32 | `water_edge_w` | Water meeting land on west side |
| 33 | `dock_planks_h` | Horizontal wooden dock planks |
| 34 | `dock_planks_v` | Vertical wooden dock planks |
| 35 | `dock_edge` | Dock edge meeting water |
| 36 | `alley` | Dark narrow alley between buildings |

**Tile sheet dimensions**: 576×16 (36 tiles in a row) or 96×96 (6×6 grid). Artist's choice on atlas layout.

---

## Decoration Sprites (placed on top of base tiles)

Larger than a single tile, placed as individual sprites within screens.

| # | Filename | Dimensions | Description |
|---|----------|-----------|-------------|
| 1 | `deco_streetlight.png` | 16×48 | Street lamp with warm light cone below. Place along road edges. |
| 2 | `deco_streetlight_broken.png` | 16×48 | Broken/flickering street lamp. Darker areas. |
| 3 | `deco_car_parked_1.png` | 32×16 | Top-down parked sedan. Dark body, red taillights. |
| 4 | `deco_car_parked_2.png` | 32×16 | Parked van/truck variant. |
| 5 | `deco_car_parked_3.png` | 24×16 | Compact car variant. |
| 6 | `deco_dumpster.png` | 24×16 | Green dumpster, top-down. Place in alleys. |
| 7 | `deco_trash_pile.png` | 16×16 | Scattered trash/debris. |
| 8 | `deco_trash_can.png` | 12×12 | Single trash can. |
| 9 | `deco_bench.png` | 24×12 | Park bench, top-down. |
| 10 | `deco_fountain.png` | 48×48 | Park fountain with water highlight. Centerpiece. |
| 11 | `deco_tree_small.png` | 24×24 | Small tree canopy (top-down circle). |
| 12 | `deco_tree_large.png` | 32×32 | Large tree canopy. |
| 13 | `deco_bush.png` | 16×12 | Low hedge/bush. |
| 14 | `deco_fire_hydrant.png` | 8×12 | Red fire hydrant on sidewalk. |
| 15 | `deco_mailbox.png` | 10×14 | Blue USPS-style mailbox. |
| 16 | `deco_phone_booth.png` | 16×16 | Phone booth on sidewalk corner. |
| 17 | `deco_manhole.png` | 16×16 | Manhole cover on road (sewer entrance hint). |
| 18 | `deco_puddle.png` | 20×12 | Rain puddle with reflection. |
| 19 | `deco_newspaper_stand.png` | 16×12 | Newspaper box on sidewalk. |
| 20 | `deco_awning.png` | 32×8 | Storefront awning (colored stripe). |
| 21 | `deco_neon_sign_1.png` | 24×16 | Neon bar/club sign (red glow). |
| 22 | `deco_neon_sign_2.png` | 24×16 | Neon restaurant sign (green/yellow). |
| 23 | `deco_fence_chain.png` | 48×8 | Chain-link fence section. |
| 24 | `deco_fence_iron.png` | 48×8 | Iron railing fence (park boundary). |
| 25 | `deco_crate_stack.png` | 24×24 | Stacked wooden crates (dock area). |
| 26 | `deco_barrel.png` | 12×14 | Metal barrel. |
| 27 | `deco_boat_small.png` | 32×16 | Small boat at dock. |
| 28 | `deco_pier_post.png` | 8×8 | Wooden pier post/piling. |
| 29 | `deco_graffiti_1.png` | 32×16 | Wall graffiti tag (environmental storytelling). |
| 30 | `deco_graffiti_2.png` | 24×12 | Smaller graffiti variant. |

---

## POI Entrance Markers (interactable)

Distinct visual markers that tell the player "you can enter here." Larger, more detailed.

| # | Filename | Dimensions | Description |
|---|----------|-----------|-------------|
| 1 | `poi_door_club.png` | 32×48 | Red-lit club entrance with neon sign above. Bouncer silhouette optional. |
| 2 | `poi_door_cathedral.png` | 48×64 | Gothic cathedral entrance — pointed arch, heavy wooden doors, gold trim. |
| 3 | `poi_manhole_sewer.png` | 24×24 | Open manhole with green mist rising. Ladder visible inside. |
| 4 | `poi_alley_entrance.png` | 32×48 | Dark alley between buildings with light at the end. |
| 5 | `poi_warehouse.png` | 48×48 | Warehouse with roll-up door, industrial look. |
| 6 | `poi_subway.png` | 48×32 | Subway entrance stairs going down, railing visible. |
| 7 | `poi_shop.png` | 32×48 | Storefront with lit window display and "OPEN" sign. |
| 8 | `poi_apartment.png` | 32×48 | Apartment building entrance with intercom panel. |

---

## NPC & Patrol Sprites (overworld versions)

Top-down sprites for characters visible on the overworld screens.

| # | Filename | Dimensions | Description |
|---|----------|-----------|-------------|
| 1 | `charlie_overworld.png` | 16×16 or 24×24 | Charlie top-down — black tuxedo, wide build, 4-direction walk frames. |
| 2 | `dog_overworld_puppy.png` | 12×12 | Small puppy following Charlie. |
| 3 | `dog_overworld_adult.png` | 14×14 | Adult dog. |
| 4 | `dog_overworld_monster.png` | 20×20 | Large monster dog. |
| 5 | `npc_woman.png` | 16×16 | Woman NPC — distinct dress color, idle animation. |
| 6 | `npc_generic_1.png` | 16×16 | Generic civilian NPC (variety). |
| 7 | `npc_generic_2.png` | 16×16 | Another civilian variant. |
| 8 | `patrol_bandit.png` | 16×16 | Bandit patrol enemy — dark clothes, visible weapon. |
| 9 | `patrol_enforcer.png` | 16×20 | Larger patrol enemy (riot enforcer type). |

---

## Invasion Overlays (per-screen)

Visual effects applied to screens that are under bandit threat.

| # | Filename | Dimensions | Description |
|---|----------|-----------|-------------|
| 1 | `overlay_threatened.png` | 320×240 | Semi-transparent red vignette/pulse. Tiles across the viewport. |
| 2 | `overlay_invaded.png` | 320×240 | Dark overlay with faction banner icon. Oppressive atmosphere. |
| 3 | `overlay_contested.png` | 320×240 | Flashing/cracked overlay. Active combat feel. |
| 4 | `icon_threat_marker.png` | 16×16 | Small skull/warning icon placed near POIs on threatened screens. |
| 5 | `icon_faction_banner.png` | 24×32 | Faction flag/banner placed on invaded screens. |

---

## Screen Background Paintings (hero screens)

For key landmark screens, paint a full unique background instead of (or layered over) the tile base. These are the screens players will remember.

| # | Screen Grid Position | Dimensions | Description |
|---|---------------------|-----------|-------------|
| 1 | (0,0) — Cathedral District | 2560×480 | Gothic cathedral dominating the screen. Stone walls, stained glass windows visible from outside, graveyard to the side. |
| 2 | (4,3) — Central Park | 2560×480 | Green park with fountain, benches, trees. The Woman NPC's home screen. Peaceful contrast to surrounding city. |
| 3 | (7,5) — Docks | 2560×480 | Wooden piers, moored boats, warehouse silhouettes. Water on the east edge. Crates and barrels. |
| 4 | (3,0) — Skyline Vista | 2560×480 | Northern edge of city. Rooftop view with Manhattan skyline in the distance. Dramatic sky. |
| 5 | (2,5) — Sewer District | 2560×480 | Street level with multiple open manholes, steam rising, industrial pipes. Green-tinted lighting. |
| 6 | (4,0) — Charlie's Home | 2560×480 | Charlie's apartment building. Ornate entrance, Italian restaurant next door, warm lighting. |

---

## Summary

### Minimum Viable Set (get the overworld playable)
- 36-tile base tileset (16×16 each) — **1 atlas image**
- 8 POI entrance markers
- 5 NPC/patrol sprites (Charlie, dog, woman, 2 patrols)
- 10 key decoration sprites (streetlights, cars, trees, dumpsters)

### Full Production Set
- 36-tile base tileset
- 30 decoration sprites
- 8 POI entrance markers
- 9 NPC/patrol sprites
- 5 invasion overlays
- 6 hero screen paintings (2560×480 each)

### Art Specs
- **Format**: PNG, transparency where needed
- **Palette**: 16–32 colors per asset, dark/moody NYC tones
- **Style**: Top-down pixel art, NES-era density
- **Filtering**: Point/nearest-neighbor (no smoothing)
- **Consistency**: All assets share the same pixel density (1px = 1px, no sub-pixel detail)
