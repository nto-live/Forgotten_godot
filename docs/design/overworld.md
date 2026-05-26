# Overworld Design

## Grid Structure

The overworld is a **dense, grid-based top-down city map** in the style of classic 8-bit overhead city views. Every tile is accounted for — buildings fill blocks as solid colored rooftops, roads form the navigable grid between them. The player walks the streets, not through buildings.

- **Grid size**: 8 columns × 6 rows (48 cells total)
- **Cell size**: 256×240 pixels (NES resolution, scaled up)
- **Orientation**: Top-down, directly above
- **Style**: Dense pixel-art city — 1980s NYC with NES-era pixel restrictions

The map is rectangular (not an island), with water/docks only on the east edge. Roads form a strict rectangular grid separating blocks. Buildings fill every non-road tile as colored rooftops. The player navigates the road grid between blocks.

---

## Full Overworld Map

```
     Col 0       Col 1       Col 2       Col 3       Col 4       Col 5       Col 6       Col 7
   ┌───────────┬───────────┬───────────┬───────────┬───────────┬───────────┬───────────┬───────────┐
R0 │  PARK     │ Luciano's │  UPTOWN   │ Gino's    │  MIDTOWN  │ Police    │  BRIDGE   │  HARBOR   │
   │  (Start)  │ (Street)  │  Streets  │ (Street)  │  Streets  │ (Cathed.) │  Road     │  Storage  │
   ├───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┤
R1 │  WEST     │  STREETS  │  STREETS  │  STREETS  │  STREETS  │  STREETS  │  STREETS  │  DOCKS    │
   │ Tenement  │           │ Club Nero │           │ Garage    │           │ Seaside   │  Workers  │
   │ (Street)  │           │ (Street)  │           │ (Street)  │           │ (Street)  │ (Street)  │
   ├───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┤
R2 │ CATHEDRAL │  STREETS  │  STREETS  │  PLAZA    │  STREETS  │  STREETS  │  STREETS  │  DOCKS    │
   │ (Cathed.) │           │           │  (NPC)    │ Warehouse │           │           │  (Water)  │
   ├───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┤
R3 │  WEST     │  STREETS  │  STREETS  │  STREETS  │  STREETS  │  STREETS  │  STREETS  │  EAST     │
   │ Speakeasy │           │ Pawn Shop │           │           │ Nightclub │           │ Smugglers │
   │ (Sewer)   │           │ (Street)  │           │           │ (Street)  │           │ (Street)  │
   ├───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┤
R4 │  SOUTH    │  STREETS  │  STREETS  │  STREETS  │  SEWER    │  STREETS  │  STREETS  │  EAST     │
   │ Junkyard  │           │           │ Tenement  │  Access   │           │           │ Shipyard  │
   │ (Street)  │           │           │ (Street)  │ (Sewer)   │           │           │ (Street)  │
   ├───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┼───────────┤
R5 │  SOUTH    │  SOUTH    │  SOUTH    │  SOUTH    │  SOUTH    │  SOUTH    │  SOUTH    │ FORTRESS  │
   │  Streets  │ Foundry   │  Streets  │  Streets  │ Rail Yard │  Streets  │  Streets  │  (BOSS)   │
   │           │ (Street)  │           │           │ (Sewer)   │           │           │ (Street)  │
   └───────────┴───────────┴───────────┴───────────┴───────────┴───────────┴───────────┴───────────┘
```

### Grid Legend

- **Streets**: Regular city blocks — buildings fill the block, roads are walkable
- **POI (named)**: Contains an entrance to a side-scrolling combat level
- **Park**: Starting area with NPC (Woman), green tiles, safe zone
- **Docks/Harbor**: Eastern edge, wooden piers over water, warehouse POIs
- **Cathedral**: Western district, gothic architecture, hard-difficulty POI
- **Sewer**: Manhole access to underground network
- **Plaza**: Open area with NPC encounters, no combat
- **Fortress**: Final boss area, heavily guarded

---

## Neighborhoods

The city is divided into five distinct visual neighborhoods, each with a unique color palette and architectural identity.

### Uptown (Row 0, Cols 0–5)

- **Feel**: Cleaner, wealthier, brownstone facades
- **Rooftop colors**: Warm brown, terracotta
- **Road style**: Well-maintained, white lane markings
- **Details**: Park trees, benches, cleaner sidewalks
- **Difficulty**: Easy (starting area)

### West Side (Col 0, Rows 1–4)

- **Feel**: Old-world, religious, narrow alleys
- **Rooftop colors**: Dark gray stone, slate blue
- **Road style**: Narrow, cobblestone-textured
- **Details**: Cathedral spires visible, iron fences, old lamps
- **Difficulty**: Medium to Hard

### Midtown (Rows 1–3, Cols 2–5)

- **Feel**: Commercial, neon, dense nightlife
- **Rooftop colors**: Mixed — red, gray, brown
- **Road style**: Wide avenues, yellow taxi sprites parked
- **Details**: Neon sign sprites on buildings, more pedestrian NPCs
- **Difficulty**: Medium

### East Side / Docks (Col 7, all rows)

- **Feel**: Industrial, waterfront, smuggling operations
- **Rooftop colors**: Rust brown, corrugated metal gray
- **Road style**: Cracked, darker asphalt
- **Details**: Crane sprites, shipping containers, wooden pier planks
- **Difficulty**: Medium to Hard

### South (Row 5)

- **Feel**: Industrial wasteland, abandoned, dangerous
- **Rooftop colors**: Dark brown, black, charred
- **Road style**: Broken, potholed
- **Details**: Smoke stacks, chain-link fences, rail tracks
- **Difficulty**: Hard to Very Hard

---

## Points of Interest

Each POI appears as a highlighted door/entrance on a building face along the road. The player presses E/Return when adjacent to enter the side-scrolling level.

| Grid Pos | Name | Type | Difficulty | Neighborhood |
|----------|------|------|------------|--------------|
| (R0,C1) | Luciano's Brothel | Street | Easy | Uptown |
| (R0,C2) | Tailor's Workshop | Street | Easy | Uptown |
| (R0,C3) | Gino's Restaurant | Street | Easy | Uptown |
| (R0,C4) | Rooftop Garden | Street | Easy | Uptown |
| (R0,C5) | Police Station | Cathedral | Hard | Midtown |
| (R0,C6) | Bridge Tollhouse | Pass (intra-city → R4,C6) | Medium | Uptown |
| (R0,C7) | Harbor Storage | Street | Medium | Docks |
| (R1,C0) | Tenement Block | Street | Medium | West |
| (R1,C1) | Barber's Basement | Street | Medium | Midtown |
| (R1,C2) | Club Nero | Street | Medium | Midtown |
| (R1,C3) | Printing Press | Street | Medium | Midtown |
| (R1,C4) | Underground Garage | Street | Medium | Midtown |
| (R1,C5) | Radio Station | Street | Medium | Midtown |
| (R1,C6) | Seaside Club | Street | Medium | East |
| (R1,C7) | Dock Workers | Street | Medium | Docks |
| (R2,C0) | The Cathedral | Cathedral | Hard | West |
| (R2,C1) | Tenement Rooftop | Street | Medium | Midtown |
| (R2,C2) | Bookmaker's Office | Street | Medium | Midtown |
| (R2,C3) | Bakery Cellar | Street | Medium | Midtown |
| (R2,C4) | Warehouse | Street | Medium | Midtown |
| (R2,C5) | Abandoned School | Cathedral | Hard | Midtown |
| (R2,C6) | Factory Floor | Street | Hard | Midtown |
| (R2,C7) | Dock Tunnel | Pass (inter-region → Drive-In Theater) | Hard | Docks |
| (R3,C0) | Basement Speakeasy | Sewer | Medium | West |
| (R3,C1) | Wine Cellar | Street | Medium | Midtown |
| (R3,C2) | Pawn Shop | Street | Medium | Midtown |
| (R3,C3) | Laundromat | Street | Medium | Midtown |
| (R3,C4) | Subway Entrance | Pass (intra-city → R0,C4) | Medium | Midtown |
| (R3,C5) | Nightclub | Street | Medium | Midtown |
| (R3,C6) | Alley Gym | Street | Hard | Midtown |
| (R3,C7) | Smugglers Den | Street | Hard | East |
| (R4,C0) | Junkyard | Street | Hard | South |
| (R4,C1) | Scrapyard Office | Street | Hard | South |
| (R4,C2) | Condemned Apartments | Street | Hard | South |
| (R4,C3) | Tenement Basement | Street | Hard | South |
| (R4,C4) | Sewer Access | Sewer | Hard | South |
| (R4,C5) | Chemical Plant | Street | Hard | South |
| (R4,C6) | Rail Underpass | Pass (inter-region → Broken Ski Slope) | Hard | South |
| (R4,C7) | Shipyard | Street | Hard | East |
| (R5,C0) | Sewer Overflow | Sewer | Hard | South |
| (R5,C1) | Foundry | Street | Hard | South |
| (R5,C2) | Abandoned Depot | Street | Hard | South |
| (R5,C3) | Coal Yard | Street | Very Hard | South |
| (R5,C4) | Rail Yard | Sewer | Very Hard | South |
| (R5,C5) | Dry Dock | Street | Very Hard | South |
| (R5,C6) | Cargo Terminal | Street | Very Hard | South |
| (R5,C7) | Coastal Fortress | Street (Boss) | Very Hard | East |

### Pass POIs

Pass POIs are shortcut passages that connect distant parts of the city or link to other overworld regions. Unlike standard combat POIs, pass POIs load a short side-scrolling traversal section (approximately 20 tiles wide) with platforms and an exit but no enemy waves. Upon completing the traversal, the player is teleported to the designated destination.

There are two categories of pass POI:

**Intra-City Passes** connect two screens within the City Center grid, allowing the player to skip multiple screens of travel:

| Pass Name | From | To | Difficulty |
|-----------|------|----|------------|
| Bridge Tollhouse | (R0,C6) | (R4,C6) | Medium |
| Subway Entrance | (R3,C4) | (R0,C4) | Medium |

**Inter-Region Passes** connect City Center to other overworld regions, serving as alternative entrances to those areas:

| Pass Name | From | To Region | Difficulty |
|-----------|------|-----------|------------|
| Dock Tunnel | (R2,C7) | Drive-In Theater | Hard |
| Rail Underpass | (R4,C6) | Broken Ski Slope | Hard |

Pass POIs are gated by difficulty: intra-city passes require medium difficulty clearance, while inter-region passes require hard difficulty clearance. If the player's level is below the required threshold, the pass POI appears locked with a level requirement indicator.

---

## Tile Types

The overworld uses a minimal but dense tileset. Every tile serves a purpose. All tiles are 16×16 pixels.

### Road Tiles

- **Asphalt** — Dark gray (#3A3A3A), base road surface
- **Asphalt + white dash (horizontal)** — Lane marking
- **Asphalt + white dash (vertical)** — Lane marking
- **Intersection** — Crossroads, no markings
- **Crosswalk** — White stripes across road
- **Manhole cover** — Dark circle on asphalt (sewer POI marker)

### Sidewalk Tiles

- **Concrete** — Light gray (#7A7A7A), walkable border between road and buildings
- **Concrete + crack** — Variation tile
- **Concrete + grate** — Steam vent decoration

### Building Rooftop Tiles (NOT walkable)

These fill city blocks as solid colored rectangles viewed from above.

- **Brick red rooftop** (#8B3A3A) — Most common
- **Brown rooftop** (#6B4226) — Brownstone
- **Gray rooftop** (#5A5A6A) — Commercial
- **Dark slate rooftop** — Industrial
- **Rooftop + chimney** — Decoration variant
- **Rooftop + AC unit** — Decoration variant
- **Rooftop + water tower** — Decoration variant
- **POI rooftop — gold** (#C8A832) — Cathedral/special
- **POI rooftop — neon red** (#D42A2A) — Club/business entrance
- **POI rooftop — green** (#2AD42A) — Park/safe

### Park Tiles

- **Grass** — Dark green (#2A6B2A)
- **Grass + tree** — Tree sprite on grass
- **Grass + bench** — Park bench
- **Grass + path** — Gray walkway through park
- **Grass + fountain** — Center decoration

### Water / Dock Tiles

- **Deep water** — Dark navy (#1A2A5A), animated wave (NOT walkable)
- **Dock plank** — Brown wood (walkable)
- **Dock plank + post** — Pier edge
- **Dock + rope** — Decoration
- **Dock + crate** — Obstacle

### Special Tiles

- **POI door** — Highlighted entrance on building edge (interaction trigger)
- **Fence** — Chain-link (NOT walkable, separates areas)
- **Rail track** — Industrial south area
- **Bridge road** — Connects to docks

---

## Collision Rules

### Walkable

- Roads (asphalt, intersections, crosswalks)
- Sidewalks (concrete variants)
- Park grass and paths
- Dock planks
- POI entrance tiles
- Bridge road

### Blocked

- Building rooftops (the bulk of the map)
- Water (deep navy tiles)
- Fences / barriers
- Barricades and stop signs (screen edges with no exit)

---

## Edge Barricades & Stop Signs

Screens that border the edge of the map or face a locked/inaccessible neighbor display visible barricades and stop signs along that edge. This gives the player clear visual feedback that they can't go that way — no invisible walls.

### Visual Elements

- **Barricades**: Orange-and-white striped construction barriers placed at regular intervals along the blocked edge. Evoke a "road closed" feel.
- **Stop signs**: Red octagonal signs on gray metal posts, placed at road intersections where they meet the blocked edge. Immediately readable as "you can't go this way."

### Placement Rules

- Barricades are spaced every ~200px along horizontal edges, ~160px along vertical edges
- Stop signs are placed where roads meet the blocked edge (at vertical road intersections for top/bottom edges, at the horizontal road for left/right edges)
- A full-width/height collision wall sits behind the barricades to physically block the player
- Barricades render at z_index 3, stop signs at z_index 4 (above roads, below UI)

### Which Edges Get Barricades

| Condition | Result |
|-----------|--------|
| Edge leads off the grid (e.g., top of row 0) | Barricades + stop signs |
| Edge leads to a locked screen | Barricades + stop signs |
| Edge leads to a valid, unlocked screen | No barricades (normal transition) |

### Design Intent

- Eliminates confusion about where the player can and can't go
- Reinforces the urban setting (construction barriers are common in NYC)
- Provides clear spatial boundaries without breaking immersion
- Locked screens can be unlocked later (barricades disappear when the neighbor unlocks)

---

## NPC Placement

### Woman NPC — Central Park (R0, C0)

- **Position**: Park starting area, on grass path tiles
- **Function**: Heals player, triggers cake quest
- **Dialogue**: "Hello darling, you look like you could use some rest..."
- **Interaction**: Press E to talk; receive healing and quest updates
- **Behavior**: Randomly appears on walkable tiles; heals Charlie on contact; if Charlie is already healed, grants XP; if Charlie has flour, triggers cake quest

### Starting Area Details (R0, C0)

- Green grass tiles, tree sprites, park benches
- Woman NPC present (healing, quest interaction)
- No enemies, no patrols
- Player spawn point for new game
- Tileset: Green grass, dark green trees, gray path tiles

---

## Bandit Invasion System

Bandits are a persistent overworld threat that creates dynamic difficulty.

### How It Works

- Bandits spawn from the **edges of the screen** and march toward POI town markers
- Each POI marker displays a **threat color** indicating current danger level
- Threat escalates over time if Charlie doesn't clear the POI
- Clearing the boss at a POI resets its threat to white (safe)

### Threat Color Progression

| Color | Meaning | Boss Present? |
|-------|---------|---------------|
| White | Safe, cleared | No |
| Light gray | Minor threat building | Easy boss |
| Yellow | Moderate threat | Medium boss |
| Orange | Serious threat | Hard boss |
| Red | Critical threat | Very hard boss |
| Red + "!" | Maximum danger | Nearly impossible boss |

### Visual Representation

- POI markers on the overworld change color to reflect threat level
- Bandit sprites are visible marching toward markers from screen edges
- Higher threat markers pulse or glow to draw attention
- The "!" indicator flashes when a marker reaches maximum threat

### Bandit Patrol Behavior

- Bandit patrols spawn on screens with active threat levels
- Patrols walk back and forth along a short patrol route near their POI
- **If the player gets close, bandits break patrol and chase Charlie** — they pursue aggressively until the player leaves the screen or engages them
- Press E near a chasing bandit to trigger a combat encounter
- Higher threat screens spawn more patrols, making avoidance harder

### The Woman Kidnapping

- Bandits can **kidnap the Woman NPC** from Central Park
- When kidnapped, she's held at the bandit-controlled POI with the highest threat
- Charlie must clear that POI's boss to rescue her
- **If the Woman is permanently killed, the game ends** — Charlie dies of depression
- This creates urgency to manage threat levels across the map

---

## Dog Companion

A stray dog can be found and adopted in the overworld.

### Location

- The dog appears as a small stray sprite on a specific road tile (discoverable through exploration)
- Press E to interact and adopt

### Overworld Behavior

- Follows Charlie at a slight distance
- Barks when enemies or bandits are nearby (audio/visual warning)
- Cannot be harmed by overworld patrols
- Enters combat levels alongside Charlie

---

## Screen Rendering

Each overworld screen is rendered using lightweight Polygon2D nodes and scaled sprites for performance. The system avoids heavy pixel-by-pixel image generation to prevent load hitches.

### Rendering Approach

- **Ground**: A small (4×4 pixel) colored image scaled to fill the full screen area (2560×480). Color varies by neighborhood type.
- **Roads**: Polygon2D rectangles for road surfaces with thin yellow center-line polygons.
- **Buildings**: Polygon2D colored rectangles with StaticBody2D collision boxes. No pixel-art detail — just solid colored blocks representing rooftops from above.
- **Barricades**: Orange Polygon2D strips along blocked edges with invisible collision walls.
- **Trees/Parks**: Polygon2D circles for tree canopies with small collision bodies for trunks.

### Performance Notes

- Screen content is loaded via `call_deferred` to prevent blocking the scene transition
- All content for a screen is grouped under a single Node2D container that gets freed on screen transition
- No large texture allocations (max texture size is 48×48 for small decorations)

---

## Scene Transitions

### Bandit Encounter Return

When Charlie enters a bandit encounter from the overworld, his exact position and current screen cell are saved. After the encounter (win or lose), he returns to the same spot on the same screen — not the starting position.

- Position is stored in GameManager metadata before the encounter transition
- The overworld's initialization prioritizes encounter-return position over save-file position
- This prevents the disorienting "teleport to start" effect after quick roadside fights
