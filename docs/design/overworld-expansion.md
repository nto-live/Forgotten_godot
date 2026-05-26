# Overworld Expansion: Multi-Region World Structure

## Overview

Protection Racket's world is **not one overworld** — it is a network of multiple **overworld regions** connected by **side-scrolling traversal legs**. The starting region is the City Center (the existing 8×6 grid). The world extends outward into additional regions, each with its own grid, NPCs, POIs, and threats.

The fundamental travel pattern is:

```
[OVERWORLD REGION]  --enter leg-->  [SIDE-SCROLLING LEG]  --exit leg-->  [OVERWORLD REGION]
```

Players can return through any traversed leg in the opposite direction. Travel is bidirectional, persistent, and gated by progression rather than one-shot.

See also: `game-overview.md` section 4 (World Structure) for the canonical definitions of regions, legs, and NPC presence contexts.

---

## Region Catalog

| Region | Grid | Theme | Status | Connecting Leg(s) |
|--------|------|-------|--------|-------------------|
| **City Center** | 8×6 (48 screens) | 1980s NYC crime city — the existing main map | Implemented (partial) | Mountain Road, Country Road, Highway Ruins, Industrial Catwalk, Canal Boat |
| **Broken Ski Slope** | 4×3 (12 screens) | Abandoned mountain ski resort, snowed-in lodge, broken lifts | Designed — `locations-broken-ski-slope.md` | Mountain Road ↔ City; Lift Cable ↔ Drive-In Theater; Rail Underpass ↔ City (Region_Pass) |
| **Drive-In Theater** | 3×3 (9 screens) | Defunct suburban drive-in, projection booth, snack bar, lot full of dead cars | Designed — `locations-drive-in-theater.md` | Country Road ↔ City; Lift Cable ↔ Broken Ski Slope; Dock Tunnel ↔ City (Region_Pass) |
| **Refinery Outskirts** | TBD | Abandoned oil refinery, chemical tanks, worker housing | Planned | Industrial Catwalk ↔ City |
| **Toxic Marshes** | TBD | Polluted swampland, sunken cargo, refuge platforms | Planned | Canal Boat ↔ City |
| **Highway Ruins** | TBD | Collapsed overpass network, abandoned vehicles, distant skyline | Planned | Highway Ruins ↔ City |

Only **City Center** is implemented today. **Broken Ski Slope** and **Drive-In Theater** are the two new regions added in this revision.

---

## Traversal Leg Catalog

A leg is a side-scrolling scene whose primary purpose is travel between regions. Legs are bidirectional and persistent. Every leg has a corresponding entrance on each end; entering the leg from either side loads the same scene with the player spawned at the matching edge.

### Leg 1: Mountain Road (City Center ↔ Broken Ski Slope)

**Type:** Winding mountain road  
**Theme:** Snow-dusted asphalt switchbacks climbing into pine forest  
**Length:** ~5 screens of side-scrolling (approx. 4000px wide)  
**Direction:** West entrance from City Center (Junkyard, Screen 4,0); east entrance from Ski Slope base (Screen 0,2)

**Hazards:**
- Black ice patches (slip + brief loss of control)
- Falling snow obscures sightlines
- Roadblocks built by mountain bandits
- Drop-off cliff edges (fall = damage and respawn at last safe spot in the leg)

**One-Time Encounters:**
- Stranded driver — a one-time NPC who can be helped or robbed; outcome alters Drive-In availability
- Wolf pack ambush — first traversal only, becomes a checkpoint after clearance
- Broken-down salt truck (interactable for a short scrap-collection minigame)

**POIs along the leg:**
- Overlook turnout (vista of the slope ahead)
- Wrecked tour bus (loot cache)
- Snowed-in lift station (locked, becomes shortcut after Ski Slope is cleared)

**Unlock requirement:** Defeat the **Foundry boss** in City Center (R5,C1) — the leg's east end is blocked by a chain-down barrier the foundry boss carries the key to.

---

### Leg 2: Country Road (City Center ↔ Drive-In Theater)

**Type:** Long, flat country road  
**Theme:** Cracked asphalt cutting through dead cornfields, telephone poles, billboards  
**Length:** ~6 screens of side-scrolling (approx. 4800px wide)  
**Direction:** South-east entrance from City Center (Shipyard, Screen 4,7); west entrance from Drive-In lot perimeter (Screen 0,1)

**Hazards:**
- Drainage ditches (forced jumps)
- Rusting abandoned cars (some functional as cover, one drivable)
- Crow swarms (telegraphed dive attacks)
- A single working level crossing — a freight train cycles through, blocking the route until it clears

**One-Time Encounters:**
- Hitchhiker NPC (one-time recruit candidate)
- Roadside vendor (one appearance, one-time-only stock)
- The "Drive-In Manager's daughter" cutscene encounter (story trigger for the Drive-In)

**POIs along the leg:**
- Abandoned diner (mini-shop NPC inside, one of the only mid-leg shops)
- Billboard graveyard (cosmetic + a few hidden caches)
- Train signal tower (climbable, used to skip the train wait once knowledge is gained)

**Unlock requirement:** Talk to **Marshal Gentry** in Town Square after completing his "lost and found" quest — he marks the country road as cleared on Charlie's mental map.

---

### Leg 3: Lift Cable (Broken Ski Slope ↔ Drive-In Theater)

**Type:** Side-scrolling cable car traversal  
**Theme:** Broken sky lift dangling between mountain and lower valley; players ride and platform along a swaying cable  
**Length:** ~4 screens of side-scrolling (approx. 3200px wide)  
**Direction:** North entrance from Ski Slope summit (Screen 2,0); south entrance from Drive-In Theater roof (Screen 1,0)

**Hazards:**
- Falling sections — segments of cable drop, forcing on-the-fly rerouting onto adjacent lines
- Wind gusts (forced movement)
- Hanging snow that breaks under weight
- Ice-coated grips (require timed jumps)

**One-Time Encounters:**
- Frozen ski instructor at the midway station (unrecoverable NPC, drops a one-time item)
- A bandit duel mid-cable (forced one-on-one with no retreat)

**POIs along the leg:**
- Midway lift station (only mid-leg save point in the world; broken ticket booth)
- Suspended maintenance shed (cache + lore notebook)

**Unlock requirement:** Repair the cable from **both** ends — requires a quest item from Broken Ski Slope **and** a generator part from Drive-In Theater. Forces players to reach both regions through the city legs first.

---

### Leg 4: Industrial Catwalk (City Center → Refinery Outskirts) *(planned)*

Pipe-laden corridor connecting City's Industrial Zone to the Refinery region. Steam vents, unstable platforms, chemical pools below. See original draft below for hazards and POIs.

### Leg 5: Canal Boat (City Center → Toxic Marshes) *(planned)*

Boat-controlled canal section through polluted waterways. Toxic water, floating debris, ambushes. See original draft below.

### Leg 6: Highway Ruins (City Center → Highway Ruins region) *(planned)*

Elevated collapsed-overpass corridor with falling sections and patrol spawn points.

---

## Region_Pass POIs (Alternative Region Entrances)

In addition to the full-length traversal legs, the City Center contains **Region_Pass POIs** — short pass-type POIs that serve as alternative entrances to other overworld regions. Unlike legs, these are entered from within the City Center grid like any other POI, load a short side-scrolling traversal section (`level_pass.tscn`), and on completion transition the player directly into the destination region.

Region_Passes are gated by hard difficulty, ensuring players have progressed sufficiently before accessing these shortcuts.

| Pass POI | City Center Screen | Destination Region | Difficulty | Notes |
|----------|-------------------|-------------------|------------|-------|
| **Dock Tunnel** | (7,2) | Drive-In Theater | Hard | Alternative entrance to Drive-In Theater; supplements the primary Country Road leg |
| **Rail Underpass** | (6,4) | Broken Ski Slope | Hard | Alternative entrance to Broken Ski Slope; supplements the primary Mountain Road leg |

### Dock Tunnel (City Center → Drive-In Theater)

A cramped dockside tunnel running beneath the waterfront. The player navigates a short traversal section through flooded passages and rusted cargo infrastructure before emerging at the Drive-In Theater region. This provides a secondary route to the Drive-In for players who have progressed into the mid-city hard-difficulty zone but haven't yet unlocked the Country Road leg via Marshal Gentry's quest.

### Rail Underpass (City Center → Broken Ski Slope)

An abandoned rail underpass cutting beneath the southern industrial district. The player traverses disused rail infrastructure and collapsed tunnel sections before emerging at the Broken Ski Slope region. This provides a secondary route to the Ski Slope for players who have reached the southern hard-difficulty zone but haven't yet defeated the Foundry boss to unlock the Mountain Road leg.

### Relationship to Legs

Region_Passes differ from legs in several ways:
- **One-directional entry**: Region_Passes are entered only from the City Center side (they appear as POIs on the city grid). Return travel uses the region's primary leg.
- **Short traversal**: Region_Passes use the standard `level_pass.tscn` scene (~20 tiles wide) rather than the multi-screen leg scenes.
- **No persistent state**: Region_Passes do not track one-time encounters or loot caches like legs do.
- **No fast-travel unlock**: Completing a Region_Pass does not establish a fast-travel point; only full leg traversal does.

---

## Leg Mechanics — Universal Rules

These rules apply to every traversal leg regardless of theme.

1. **Bidirectional**: Each leg is a single scene. Entering from either end loads the same scene; the player spawns at the matching edge.
2. **Persistent state**: Cleared one-time encounters, looted caches, recruited NPCs, and broken roadblocks persist when the leg is re-entered from either direction.
3. **Defeat behavior**: If Charlie is defeated mid-leg, he is returned to the **entrance side** of the leg with one HP, not to an overworld save position from a different region.
4. **Fast travel gating**: A fast-travel point is established at each leg's destination only after the leg has been **fully traversed in both directions**. Crossing once doesn't unlock fast travel — players must prove they know the way back.
5. **Save persistence**: The autosave triggers at the leg's destination side after a successful crossing. Mid-leg save points exist only where a POI explicitly grants one (e.g. the Lift Cable midway station).
6. **No loading screen between leg segments**: Legs scroll continuously. Region-to-leg transitions use the same fade used by overworld POI entry.
7. **Leg-only NPCs**: NPCs marked as **One-Time Encounter** with a leg as their location appear exclusively inside that leg's scene and are persisted in the leg's state.

---

## NPC Placement Across Multi-Region World

NPCs sit in exactly one of three contexts (canonical definitions in `game-overview.md` section 4):

| Context | Where They Live | Lifecycle |
|---------|----------------|-----------|
| **Overworld NPC** | Pinned to a specific screen in a specific overworld region | Reappear on screen entry until story-removed |
| **Side-Scroller Mission NPC** | Spawn inside a specific POI's combat level | Per-mission instance |
| **One-Time Encounter NPC** | Spawn at a scripted point inside a leg or at a story beat | Resolved permanently after first interaction |

Every entry in `npcs-batchN.md` documents must declare which context it belongs to. The placement loader uses this to decide whether to spawn the NPC from the region's screen-instantiation logic, the level's mission-spawn logic, or the leg's one-time-encounter table.

---

## Implementation Notes

1. **Region container scenes**: Each overworld region is a separate scene (`scenes/overworld_<region>.tscn`) loaded by an `OverworldRegionManager` autoload. Switching regions is an explicit transition through a leg.
2. **Leg scenes**: Each leg is a side-scrolling scene (`scenes/leg_<name>.tscn`) registered with the `LegManager` autoload. The manager tracks per-leg state (encounters cleared, items looted) and persists it to the save file.
3. **Bidirectional spawn anchors**: Each leg scene declares two named entrance markers (`entrance_west`, `entrance_east`); the LegManager spawns the player at the marker matching the inbound direction.
4. **Region grid sizes vary**: The City Center is 8×6, but Broken Ski Slope is 4×3 and Drive-In Theater is 3×3. Region scripts must read their grid dimensions from a region descriptor rather than hardcoding 8×6.
5. **Vehicle integration**: The Cadillac (see `car-system.md`) can traverse legs. Vehicle physics in legs are simplified: forward/back movement only, with leg-specific obstacles forcing dismount.
6. **NPC mobility**: A small set of NPCs may appear in more than one region as part of a quest chain — these are explicit story exceptions and are noted on each NPC's batch entry.

---

## Quest Connections (updated)

| Leg | Quest tie-ins |
|-----|---------------|
| **Mountain Road** | Foundry boss key item; stranded driver branch (alters Drive-In manager's stance) |
| **Country Road** | Marshal Gentry's "lost and found"; hitchhiker recruit branch |
| **Lift Cable** | Cross-region quest requiring a part from each end (Sky Slope generator + Drive-In ticket motor) |
| **Industrial Catwalk** | Miss Petalgrave's seed restoration |
| **Canal Boat** | Dockyard Moses' daughter rescue |
| **Highway Ruins** | Choir Marshal's safe-route quest |

---

## Summary

The world is a graph of **overworld regions** connected by **bidirectional side-scrolling legs**. The City Center is the starting hub. The first two new regions added beyond the city are the **Broken Ski Slope** and the **Drive-In Theater**, connected to the city by the **Mountain Road** and **Country Road** legs respectively, and to each other by the **Lift Cable** leg. Additionally, **Region_Pass POIs** (Dock Tunnel and Rail Underpass) provide alternative hard-difficulty entrances from City Center to Drive-In Theater and Broken Ski Slope respectively. NPCs live in overworld regions, in side-scroller mission levels, or as one-time encounters along legs and story beats. Players can always return through any traversed leg if they remember the way.
