# Drive-In Theater

## Overview

The Drive-In Theater is the second overworld region beyond the city. It is reached via the **Country Road** traversal leg from the city's Shipyard exit. Once a popular suburban movie lot, it has been overrun by a gang of "movie-mad" raiders who project endless looping films across a cracked screen and treat the projection booth as a throne room.

The lot itself is a maze of dead cars, bent speaker poles, and sun-bleached signage. The concession stand is half a fortress. The screen tower is structurally unsound but climbable. At night the projector runs on its own.

This region is **smaller than the Broken Ski Slope** — a 3×3 screen grid (9 screens). It is concentrated and theatrical, with a strong Saturday-night feel.

---

## Region Type

- **Grid**: 3 columns × 3 rows = 9 screens
- **Screen size**: 2560×480 pixels (same as city)
- **Theme palette**: Faded neon pink, sun-bleached yellow, asphalt black, projector-light white, Coca-Cola red on signage
- **Difficulty band**: Medium (slightly easier than Broken Ski Slope; the region is more about story than combat)

---

## Connecting Legs

| Leg | Endpoint Screen | Direction | Notes |
|-----|----------------|-----------|-------|
| **Country Road** | Screen (0,1) — Lot Perimeter | West edge | Returns to City Center Shipyard (R4,C7) |
| **Lift Cable** | Screen (1,0) — Screen Tower Roof | North edge | Travels to Broken Ski Slope summit |

Players arrive from the city via Country Road into Screen (0,1). The Lift Cable leg endpoint sits on top of the projection screen tower in Screen (1,0) and unlocks once both regions have donated parts to the cable repair.

---

## Region Map

```
     Col 0           Col 1           Col 2
   ┌──────────────┬──────────────┬──────────────┐
R0 │  PROJECTION  │  SCREEN      │  BURNT       │
   │  BOOTH       │  TOWER       │  CADILLAC    │
   │  (Cathedral) │  (Leg North) │  ROW         │
   ├──────────────┼──────────────┼──────────────┤
R1 │  LOT         │  CONCESSION  │  PARK BOSS   │
   │  PERIMETER   │  STAND       │  ARENA       │
   │  (Leg West)  │  (Cathedral) │  (Boss)      │
   ├──────────────┼──────────────┼──────────────┤
R2 │  TICKET      │  CAR LOT     │  RESTROOM    │
   │  GATEHOUSE   │  CENTER      │  BLOCK       │
   │  (Street)    │              │  (Sewer)     │
   └──────────────┴──────────────┴──────────────┘
```

### Grid Legend

- **Streets**: Asphalt lot, ticket booth, parking
- **Cathedral**: Large interior POI (Projection Booth, Concession Stand)
- **Sewer**: Enclosed POI (Restroom Block)
- **Boss**: Park Boss Arena — final region encounter
- **Leg endpoint**: Connection to a traversal leg

---

## Screens

### Screen 0,1 — Lot Perimeter *(Country Road leg endpoint)*

**Type:** Region entry; leg overlap  
**Description:** A chain-link gate at the edge of the lot, half-collapsed. Posters from forgotten films flap in the wind. Charlie enters here from the Country Road.

**NPCs:**
- **Reel-Eye Doreen** — Former usherette who never left. Overworld NPC. Informant (region map and threat colors), Shopkeeper (sells "ticket stubs" used as multi-purpose currency in this region only).

**POIs:**
- Lot perimeter (no combat)
- Faded poster wall (cosmetic + lore)
- Coin-operated map ("ticket stub" sink that reveals other regions on Charlie's map)

---

### Screen 1,1 — Concession Stand

**Type:** Cathedral-style interior POI  
**Description:** The concession stand has been fortified into a barricade with the popcorn machine still running. Inside it's hot, greasy, and full of armed snack workers.

**NPCs:**
- **The Manager** — Owner of the drive-in, holed up in his office above the popcorn machine. Side-Scroller Mission NPC (inside the POI). Quest Giver (his daughter is in the Country Road leg as a one-time encounter), Boss of the Concession Stand POI.

**POIs:**
- Concession Stand interior (multi-floor side-scrolling level — main counter, popcorn line, manager's office)
- Boss: **The Manager** (medium difficulty; phase change when his daughter's locket is shown)
- Reward: Drive-In master key, opens the Restroom Block sewer entrance

---

### Screen 2,1 — Park Boss Arena *(Region Boss)*

**Type:** Region boss screen  
**Description:** The center back row of the lot, the sweet spot where the projector beam shines brightest. The region boss fights here, lit by the looping film.

**NPCs:**
- **The Reel King** — Region Boss. Side-Scroller Mission style fight against a film-mad gang leader who throws projector reels and summons "audience members" (minion enemies seated in the rusted cars around the arena). Hard difficulty.

**POIs:**
- Park Boss arena
- Reward on victory: Region cleared status, unlocks the projector to be permanently shut off, makes Burnt Cadillac Row safely traversable

---

### Screen 0,0 — Projection Booth

**Type:** Cathedral-style interior POI  
**Description:** A small stone booth at the back of the lot housing an enormous, ancient projector. The Reel King's lieutenants run the booth and rewind reels for him.

**NPCs:**
- **The Projectionist** — Half-blind, wholly devoted to the projector. Side-Scroller Mission NPC. Sub-boss of the Projection Booth POI.
- **Splice the Errand Boy** — A child who runs reels between booth and screen tower. Overworld NPC (becomes a recruit candidate after first defeat).

**POIs:**
- Projection Booth interior (vertical side-scrolling level — projector floor, control room, roof catwalk)
- Sub-boss: **The Projectionist** (medium difficulty)
- Reward: Reel of the **lost film** (lore item, opens a one-time encounter cutscene at the Country Road's Drive-In Manager's daughter trigger)

---

### Screen 1,0 — Screen Tower *(Lift Cable leg endpoint)*

**Type:** Region edge; leg connection  
**Description:** A tall, weather-bowed projection screen rising above the lot. Steel scaffolding climbs the back. The Lift Cable leg's south anchor is bolted to the top.

**NPCs:**
- **Wires** — A nervous tech who maintains the cable. Overworld NPC. Quest Giver ("Repair the lift" — second half of the Lift Cable unlock; needs the projector motor he's afraid to remove).

**POIs:**
- Screen Tower exterior (climbable scaffolding, vertical traversal)
- Roof catwalk (Lift Cable leg entrance, locked until cable is repaired)
- Hidden hatch behind the screen (small loot stash, requires light source)

---

### Screen 2,0 — Burnt Cadillac Row

**Type:** Open overworld screen, ambient hazard  
**Description:** A row of charred Cadillacs, the result of a years-old fire fight. Some still leak fuel. The projector beam aimed at the screen passes through this screen overhead — while the Reel King is alive, walking under the beam triggers a "spotlight encounter" that summons audience-member minions.

**NPCs:**
- **Old Smoke** — A man who lives in the trunk of the largest burnt Cadillac. One-Time Encounter NPC. Trades a single rare item (oil-can grenade) for a flask from the city.

**POIs:**
- Drivable burnt Cadillac (after the Reel King is dead — repairable into a region-only vehicle)
- Spotlight encounter trigger (active until Reel King dies)

---

### Screen 0,2 — Ticket Gatehouse

**Type:** Street-style POI  
**Description:** The original ticket booth at the front of the lot. Now a barricaded checkpoint manned by raiders who charge "ticket stubs" to let visitors through.

**NPCs:**
- **Stub-Hand Riley** — Raider gatekeeper, also a fence for stolen city goods. Overworld NPC. Shopkeeper (illicit goods using ticket stubs), gatekeeper for re-entry from the Country Road.

**POIs:**
- Ticket Gatehouse interior (small side-scrolling combat level)
- Boss: **Bouncer Bryn** (medium difficulty)
- Reward: A handful of permanent ticket stubs

---

### Screen 1,2 — Car Lot Center

**Type:** Open overworld screen, ambient combat  
**Description:** The center of the parking field. Speaker poles still stand, some still hum static. Random encounters with raider crews who hide between rows of cars.

**NPCs:**
- **The Roving Concession Cart** — A pushed snack cart manned by a kid named **Pop**. Overworld NPC, **moves between Screens (1,2) and (1,1)** based on time of day. Shopkeeper (food consumables).

**POIs:**
- None — pure traversal screen with ambient encounters

---

### Screen 2,2 — Restroom Block

**Type:** Sewer-style enclosed POI  
**Description:** Concrete restroom block, half-flooded, half-fortified. Raiders use it as a stash. A second sewer entrance to the city's sewer network is rumored to come up here, but it's blocked off.

**NPCs:**
- **Mop-and-Bucket Maggs** — Custodian who keeps the place from collapsing. Side-Scroller Mission NPC. Shopkeeper inside the POI (cleaning supplies turned weapons; bleach bombs, etc.).

**POIs:**
- Restroom Block interior (sewer-style enclosed combat level — corridors, stalls as cover, drainage tunnels)
- Boss: **The Pipe Bandit** (medium difficulty)
- Reward: Drainage map (suggests a future leg connecting to the city sewers — planned, not implemented)

---

## Connecting Legs

- **Country Road** (Screen 0,1 west exit) — see `overworld-expansion.md` Leg 2
- **Lift Cable** (Screen 1,0 north exit) — see `overworld-expansion.md` Leg 3

---

## Region NPC Roster Summary

| NPC | Screen | Presence Context | Role |
|-----|--------|-----------------|------|
| Reel-Eye Doreen | 0,1 | Overworld | Informant, Shopkeeper |
| The Manager | 1,1 | Side-Scroller Mission | Quest Giver, Boss |
| The Reel King | 2,1 | Side-Scroller Mission | Region Boss |
| The Projectionist | 0,0 | Side-Scroller Mission | Sub-boss |
| Splice the Errand Boy | 0,0 | Overworld | Recruit candidate |
| Wires | 1,0 | Overworld | Quest Giver |
| Old Smoke | 2,0 | One-Time Encounter | Trader |
| Stub-Hand Riley | 0,2 | Overworld | Shopkeeper, Gatekeeper |
| Bouncer Bryn | 0,2 | Side-Scroller Mission | POI Boss |
| Pop the Cart Kid | 1,2 | Overworld (mobile) | Shopkeeper |
| Mop-and-Bucket Maggs | 2,2 | Side-Scroller Mission | Shopkeeper, in-POI |
| The Pipe Bandit | 2,2 | Side-Scroller Mission | POI Boss |

---

## Notes

The Drive-In Theater leans into theatricality — the Reel King's spotlight beam, the looping film, the "audience member" minions in dead cars — to give the region a strong scene-presence after the snowy seriousness of the Broken Ski Slope. It is intentionally **smaller and shorter** than the Slope (9 screens vs 12), so a player can complete a focused run from Country Road entrance to Reel King kill in a single play session.

Like every region, the Drive-In is bidirectionally accessible. The region's threat color tracks across saves and resets to white once the Reel King falls. The Lift Cable leg unlocks only after both Wires (here) and the Cable Whisperer (Broken Ski Slope) hand over their respective parts.
