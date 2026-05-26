# Broken Ski Slope

## Overview

The Broken Ski Slope is the first overworld region beyond the city. It sits high on a mountain reached by the **Mountain Road** traversal leg. The resort has been abandoned for years — the lodge is half-buried in snow, the chairlift is rusted into a single creaking arc, and the slope itself is gouged with ice crevasses and dead pines. Wolves, mountain bandits, and a frostbitten hermit cult have moved into the empty buildings.

The slope is a **smaller region** than the city — a 4×3 screen grid (12 screens). Its compactness is intentional: every screen has a deliberate hazard or NPC. There are no filler streets here.

---

## Region Type

- **Grid**: 4 columns × 3 rows = 12 screens
- **Screen size**: 2560×480 pixels (same as city)
- **Theme palette**: Snow white, slate gray, pine green, frostbite blue, rust red on lift towers
- **Difficulty band**: Medium to Hard (Charlie should arrive having cleared the city's Foundry boss)

---

## Connecting Legs

| Leg | Endpoint Screen | Direction | Notes |
|-----|----------------|-----------|-------|
| **Mountain Road** | Screen (0,2) — Slope Base | West edge | Returns to City Center Junkyard (R4,C0) |
| **Lift Cable** | Screen (2,0) — Summit Lift House | North edge | Travels to Drive-In Theater roof |

Players arrive from the city via Mountain Road into Screen (0,2). From there they explore the slope grid. The Lift Cable leg unlocks once both this region and the Drive-In Theater have been reached and a quest item from each is recovered.

---

## Region Map

```
     Col 0           Col 1           Col 2           Col 3
   ┌──────────────┬──────────────┬──────────────┬──────────────┐
R0 │  PINE WALL   │  CREVASSE    │  SUMMIT      │  AVALANCHE   │
   │  (locked)    │  (Sewer-     │  Lift House  │  (Boss)      │
   │              │   style)     │  (Leg North) │              │
   ├──────────────┼──────────────┼──────────────┼──────────────┤
R1 │  PATROL TOW. │  SLOPE MID   │  FROZEN      │  HERMIT      │
   │  (Street     │              │  CHAIRLIFT   │  CHAPEL      │
   │   POI)       │              │              │  (Cathedral) │
   ├──────────────┼──────────────┼──────────────┼──────────────┤
R2 │  SLOPE BASE  │  LODGE       │  PARKING LOT │  GONDOLA     │
   │  (Leg West)  │  Entrance    │              │  GRAVEYARD   │
   │              │  (Cathedral) │              │  (Sewer)     │
   └──────────────┴──────────────┴──────────────┴──────────────┘
```

### Grid Legend

- **Streets**: Mountain road / packed snow path
- **Cathedral**: Large interior POI (Lodge, Hermit Chapel)
- **Sewer**: Underground or enclosed POI (Crevasse, Gondola Graveyard)
- **Boss**: Avalanche Field — final region encounter
- **Leg endpoint**: Connection to a traversal leg

---

## Screens

### Screen 0,2 — Slope Base *(Mountain Road leg endpoint)*

**Type:** Region entry; safe overlap with the leg's east terminus  
**Description:** Charlie steps off the Mountain Road into the abandoned ticket plaza. Vending machines stand frozen open. A weatherproof map board shows the slope ahead.

**NPCs:**
- **Tilt the Lifty** — Old chairlift operator who never left his post. Overworld NPC. Shopkeeper (sells tickets that act as keys to unlock the Frozen Chairlift in Screen 2,1) and Informant (warns about the Avalanche Field boss).

**POIs:**
- Ticket plaza (no combat)
- Vending machines (cosmetic + small consumables)
- Map board (shows region map and current cleared status)

---

### Screen 1,2 — Lodge Entrance

**Type:** Cathedral-style large interior POI  
**Description:** A timber-and-stone alpine lodge half-buried in drifts. The fireplace inside still works. Hermit cultists hold the upstairs.

**NPCs:**
- **The Lodge Keeper** — Withered concierge running a black-market warm-clothing shop in the cloakroom. Overworld NPC. Shopkeeper (cold-resistance gear) and Quest Giver ("Find the lodge's stolen guestbook" leads to Pine Wall).

**POIs:**
- Lodge interior (side-scrolling combat level, multi-floor — fireplace lobby, kitchen, upstairs guest hall)
- Boss of the lodge POI: **The Frostbitten Concierge** (medium difficulty)
- Backroom save point unlocked by clearing the lodge

---

### Screen 2,2 — Parking Lot

**Type:** Open overworld screen, ambient combat encounters  
**Description:** A wide flat lot full of buried cars. Some still have keys. Distant howling.

**NPCs:**
- **Wolfheart Anya** — Mountain courier who survived a wolf attack and stayed. One-Time Encounter NPC (first visit only). Recruit candidate — joins as an Ally if Charlie shares one of his consumables, vanishes otherwise.

**POIs:**
- Buried cars (one drivable Cadillac variant, requires the lodge's spare battery)
- Snowbank caches (XP coins)

---

### Screen 3,2 — Gondola Graveyard

**Type:** Sewer-style enclosed POI  
**Description:** A junkyard of fallen gondola cars piled into a closed canyon. Dim, claustrophobic, full of crevices.

**NPCs:**
- **The Cable Whisperer** — A hermit who lives inside a wedged gondola car, talking to the cables as if they answered. Overworld NPC. Quest Giver ("Repair the lift" — half of the Lift Cable leg unlock).

**POIs:**
- Gondola Graveyard interior (side-scrolling combat level, narrow corridor through fallen cars)
- Boss: **The Cracked Gondolier** (medium difficulty)
- Generator part drop (used to unlock the Lift Cable leg)

---

### Screen 0,1 — Patrol Tower

**Type:** Street-style POI  
**Description:** A ranger watchtower commandeered by mountain bandits. Sniper positions cover most of the slope screens.

**NPCs:**
- **Tower Bandit Leader** — Side-Scroller Mission NPC (boss inside the POI, not on the overworld).

**POIs:**
- Patrol Tower interior (vertical side-scrolling level — climb up, top is boss room)
- Boss: **Spotter Mags** (medium difficulty, ranged-heavy)
- Reward: Sniper rifle pickup, unlocks long-range options

---

### Screen 1,1 — Slope Mid

**Type:** Open overworld screen  
**Description:** The actual ski run. A sloped overworld screen where Charlie's footing slides slightly, mimicking the hill. No POI, but rich in ambient encounters.

**NPCs:**
- **Two-Pole Pete** — A retired ski instructor still in his uniform, glide-walking. Overworld NPC. Trainer (teaches a slide-attack ability), Informant (warns about the Avalanche Field).

**POIs:**
- None — pure traversal screen
- Random encounter: wolf pack (small, recurring)

---

### Screen 2,1 — Frozen Chairlift

**Type:** Vertical traversal screen  
**Description:** The chairlift loops between Screens (2,0) and (2,1). Riding it is a quick way to skip from the summit to the mid-slope after Tilt's tickets are bought. The screen also doubles as the second half of the Lift Cable leg's region-side anchor.

**NPCs:** None (cable runs through this screen but no static NPC).

**POIs:**
- Chairlift mount station (interactive — fast-travel between (2,0) and (2,1) once tickets are owned)

---

### Screen 3,1 — Hermit Chapel

**Type:** Cathedral-style interior POI  
**Description:** A tiny one-room timber chapel built by a frostbitten hermit cult. The cult worships the avalanche.

**NPCs:**
- **Brother Kalvin** — Cult founder, calm and unsettling. Side-Scroller Mission NPC inside the chapel POI. Quest Giver ("Survive the Avalanche") and quest gate for the Avalanche Field boss.

**POIs:**
- Hermit Chapel interior (small side-scrolling combat level)
- Boss of the chapel POI: **Brother Kalvin** himself (hard difficulty, opera-resistant)
- Reward: Avalanche Talisman (required to enter Screen 3,0 boss arena)

---

### Screen 1,0 — Crevasse

**Type:** Sewer-style POI  
**Description:** A deep blue ice crevasse with a frozen-over surface and a fall-through entrance.

**NPCs:**
- **Lila in the Ice** — A mountaineer trapped under the ice, visible but unreachable until rescued. One-Time Encounter NPC. Cannot be saved on first visit; rescue requires the Avalanche Talisman.

**POIs:**
- Crevasse (vertical sewer-style level, descending through ice galleries)
- Mid-level boss: **The Frost Crawler** (medium-hard)
- Reward: Lila's testimony (story-critical), warmth amulet drop

---

### Screen 2,0 — Summit Lift House *(Lift Cable leg endpoint)*

**Type:** Region edge; leg connection  
**Description:** The summit station of the broken chairlift. Wind and white. The Lift Cable leg's south anchor is here.

**NPCs:**
- **The Stationmaster's Recording** — A looped voice recording from a long-dead stationmaster, playing on a wind-powered tape reel. Not an NPC in the strict sense, but counts as a one-time interaction granting lore.

**POIs:**
- Summit lift house (no combat — safe zone)
- Lift Cable leg entrance (locked until the cable is repaired with parts from both regions)

---

### Screen 0,0 — Pine Wall *(locked screen)*

**Type:** Initially blocked; unlocks with story progress  
**Description:** A wall of giant fallen pines blocks the screen. Behind it: a hidden cabin with a memory of Charlie's past. Unlocks after recovering the lodge's stolen guestbook.

**NPCs (post-unlock):**
- **The Veiled Sister** — A figure who knows Charlie from before the city. Overworld NPC. Story-critical Quest Giver (sabbatical-related milestone — see `game-overview.md` section 9).

**POIs (post-unlock):**
- Hidden cabin interior (small cathedral-style POI)
- Boss: **None** — story scene
- Reward: Sabbatical condition flag (see hidden mechanics)

---

### Screen 3,0 — Avalanche Field *(Region Boss)*

**Type:** Region boss screen  
**Description:** A wide white field at the slope's lip. Snow loaded above. The Avalanche Talisman from Hermit Chapel calms the snow long enough to fight; without it, the screen kills Charlie outright when entered.

**NPCs (boss only):**
- **The Avalanche** — Region Boss. Side-Scroller Mission style fight on a flat snow arena. The boss is the avalanche itself — a moving wall plus environmental hazards plus minion bandits riding it. Hard difficulty.

**POIs:**
- Avalanche arena (boss fight only)
- Reward on victory: Region cleared status (slope's threat color resets to white), opens Pine Wall for the Veiled Sister

---

## Connecting Legs

- **Mountain Road** (Screen 0,2 west exit) — see `overworld-expansion.md` Leg 1
- **Lift Cable** (Screen 2,0 north exit) — see `overworld-expansion.md` Leg 3

---

## Region NPC Roster Summary

| NPC | Screen | Presence Context | Role |
|-----|--------|-----------------|------|
| Tilt the Lifty | 0,2 | Overworld | Shopkeeper, Informant |
| The Lodge Keeper | 1,2 | Overworld | Shopkeeper, Quest Giver |
| Wolfheart Anya | 2,2 | One-Time Encounter | Recruit candidate |
| The Cable Whisperer | 3,2 | Overworld | Quest Giver |
| Tower Bandit Leader | 0,1 | Side-Scroller Mission | Boss |
| Two-Pole Pete | 1,1 | Overworld | Trainer, Informant |
| Brother Kalvin | 3,1 | Side-Scroller Mission | Quest Giver, Boss |
| Lila in the Ice | 1,0 | One-Time Encounter | Rescue target |
| The Stationmaster's Recording | 2,0 | One-Time Encounter | Lore object |
| The Veiled Sister | 0,0 | Overworld (post-unlock) | Story Quest Giver |
| The Avalanche | 3,0 | Side-Scroller Mission | Region Boss |

---

## Notes

The Broken Ski Slope is intentionally **dense and small**. Its 12 screens carry as much hazard variety as the city's 48 because every screen has a clear function. The region also serves as Charlie's first encounter with the **multi-region world structure** — once he completes a return trip on the Mountain Road leg, the game shows him a "Region Cleared" notification and unlocks fast travel between Slope Base and the city Junkyard.
