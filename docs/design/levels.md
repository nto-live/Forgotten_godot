# Level Design

All side-scrolling combat levels use wave-based encounters, multiple elevation levels, and strategic item placement. Levels are entered from the overworld via Points of Interest and completed by clearing all enemy waves.

---

## Level Dimensions

Choose dimensions based on level type and difficulty:

| Type | Width | Height | Reason |
|------|-------|--------|--------|
| Street (Easy) | 25 tiles (400px) | 15 tiles (240px) | More horizontal challenge |
| Street (Medium) | 30 tiles (480px) | 18 tiles (288px) | Balanced complexity |
| Cathedral | 35 tiles (560px) | 20 tiles (320px) | Emphasis on vertical |
| Sewer | 30 tiles (480px) | 18 tiles (288px) | Water hazards reduce playable area |
| Traversal Leg | 60-100 tiles (960-1600px) | 15 tiles (240px) | Long horizontal travel; minimal vertical complexity |

All tiles are 16x16 pixels. Pixels-per-unit is 16.

---

## Platform Height Reference

Define 5 clear elevation levels for consistent vertical gameplay:

```
Height 4:  [TOP ROOFTOP - dangerous but visible]
Height 3:  [UPPER LEDGES - accessible via ladder]
Height 2:  [MIDDLE PLATFORMS - main combat area]
Height 1:  [LOWER PLATFORMS - water, hazards]
Height 0:  [GROUND FLOOR - solid, safe]
```

Minimum gap between platforms: 1.5 tiles.

**Note:** Traversal Legs typically use only Heights 0–2; verticality in legs is reserved for hazards (rope swings, falling sections, ladder shortcuts) rather than combat layering.

### Vertical Gap Sizes

- **Small gaps (1 tile)**: Easy navigation
- **Medium gaps (2 tiles)**: Standard jump
- **Large gaps (3+ tiles)**: Requires running start
- **Water gap**: Fall = damage, respawn at safe spot

---

## Level Type Templates

### Street Level

**Parallax layers**: See game-overview.md (sunset/night sky, skyline silhouette, brownstones, brick storefronts, street lamps).

**Gameplay tiles** (16x16):
- Brick wall (red, multiple variations)
- Brick wall + window (lit/unlit)
- Brick wall + fire escape
- Concrete platform (rooftop)
- Metal grate platform
- Wooden crate (pushable obstacle)
- Dumpster (obstacle)
- Street lamp (foreground decoration)
- Neon sign tiles (animated glow)
- Awning (colored fabric over storefront)
- Chain-link fence section

**Features**:
- Multiple elevation levels: ground floor, first floor, rooftop access
- Ladders/ropes for vertical navigation between platforms
- Platform chains to progress through connected platforms
- Wave encounters as player advances
- Boss room at end

**Layout example**:
```
(Top)      [ROOFTOP - empty safe zone]
           [empty]
           
           [=========LADDER=========]
           
(Middle)   [PLATFORM] [GAP] [PLATFORM] [PLATFORM]
           
(Bottom)   [==MAIN GROUND==] [WATER HAZARD] [GROUND==]
                    
(Exit)     [EXIT DOOR at right end]
```

**Tileset palette**: Warm red/brown bricks, dark wooden window frames, gold and black signage, cast iron fire escapes, ornamental cornices.

---

### Cathedral Level

**Parallax layers**: See game-overview.md (stained glass color wash, gothic arches, stone pillars with chandeliers, carved walls with candelabras, candle flames and dust).

**Gameplay tiles** (16x16):
- Stone wall (blue-gray, carved detail)
- Stone wall + arch
- Stone column (vertical)
- Wooden beam platform (narrow walkway)
- Stone platform (balcony)
- Stained glass window (colored, background)
- Chandelier (hanging decoration)
- Candelabra (foreground)
- Pew (obstacle)
- Altar stone
- Bell (bell tower area)
- Iron railing

**Features**:
- Gothic verticality: tall ceilings, multiple balconies
- Chandeliers as additional vertical navigation
- Rope/ledge climbing for complex vertical puzzles
- Multiple chambers with boss in central nave

**Layout example**:
```
Height 4:  [BELL TOWER - high platform, elite enemies]
Height 3:  [CHOIR LOFT - mid-level platforms]
Height 2:  [NAVE - main combat arena]
Height 1:  [CRYPT - lower level with secrets]
Height 0:  [ALTAR - boss room center]
```

**Tileset palette**: Teal/blue stone walls, golden accents and decorative details, arched ceilings, colorful stained glass, candles and chandeliers.

**Echo Advantage (Hidden Mechanic)**:

The cathedral's vaulted ceilings and stone acoustics secretly amplify Charlie's opera voice. This is never communicated to the player — it just feels like voice attacks work better here.

- Sonic Cry range doubled (48px → 96px)
- Operatic Scream range doubled (32px → 64px)
- Both voice cooldowns halved (15s → 7.5s, 8s → 4s)
- Thematic justification: an opera singer in a cathedral with perfect acoustics
- Design intent: gives Charlie a hidden edge in the hardest level type without making it obvious. Players who lean into voice attacks will find the cathedral surprisingly manageable. Players who ignore voice abilities won't notice the buff.

---

### Sewer Level

**Parallax layers**: See game-overview.md (solid black, distant tunnel openings with green glow, large pipes with dripping water, brick walls with slime, water drops and rats).

**Gameplay tiles** (16x16):
- Brick tunnel wall (dark, wet)
- Brick tunnel wall + slime
- Metal pipe (horizontal)
- Metal pipe (vertical)
- Metal pipe (junction/elbow)
- Grate platform (walkable)
- Toxic water surface (animated, green — damage)
- Valve wheel (decoration)
- Dripping water (animated foreground)
- Ladder rungs (climbable)
- Concrete ledge (platform)
- Rat sprite (foreground decoration)

**Features**:
- Multi-chamber design connected through pipes and passages
- Water hazards: toxic water at bottom, must use platforms
- Rope/pipe climbing as navigation puzzle element
- Narrow passages creating tactical bottlenecks

**Layout example**:
```
Height 4:  [UPPER PIPES - narrow pipe network]
Height 3:  [WALKWAYS - platform chains]
Height 2:  [MAIN PASSAGE - combat area]
Height 1:  [WATER CHAMBER - platforms over toxic water]
Height 0:  [DEEP SEWER - boss area, toughest enemies]
```

**Tileset palette**: Rusty metal pipes, dark green/brown tones, wet concrete/stone, glowing hazard indicators, dripping water effects.

---

### Traversal Leg

Side-scrolling scenes that connect overworld regions. The goal is movement, not combat.

**Parallax layers**: Match the destination region. Mountain Road uses snowy peaks and pine silhouettes; Country Road uses dead cornfields and distant farmhouses; Lift Cable uses sky and a slowly-receding mountain ridge.

**Gameplay tiles** (16x16):
- Asphalt road / packed snow / cable rail (themed per leg)
- Roadside post / pine trunk / pylon (vertical decoration)
- Hazard zone marker (black ice patch, drainage ditch, falling snow zone)
- Rest checkpoint platform (small safe stand-on tile, mid-leg)
- Region-edge gate (visual marker for entrance/exit)
- One-time encounter trigger (invisible volume; consumed on first cross)

**Features**:
- Long horizontal layout, 60-100 tiles wide, mostly Height 0-2
- **Bidirectional**: same scene loads regardless of travel direction; spawn point matches the inbound region edge
- **One-time encounter slots**: 2-4 scripted points along the leg that play once and persist as cleared
- **Persistent state**: cleared encounters, looted caches, repaired roadblocks remain on subsequent crossings
- **Defeat behavior**: defeat returns the player to the entrance side, never to a saved overworld position from a different region
- **Mid-leg save points**: only at explicit POIs (e.g. Lift Cable's midway station); most legs have no mid-leg save
- **No wave gating**: enemies are placed, not wave-spawned; the player can run past most encounters if survival is preferred over loot

**Layout example (Mountain Road)**:
```
Height 2:  [PINE CANOPY - decoration only]
Height 1:  [SHORTCUT LEDGE - reachable after wolf-pack cleared]
Height 0:  [ROAD - main travel path] [BLACK ICE] [TURNOUT] [ROADBLOCK] [WRECKED BUS]

Entrance West: City-side gate (back to Junkyard)
Entrance East: Slope Base gate (forward to Broken Ski Slope)
One-time encounters: Stranded driver (Tile 20), Wolf-pack ambush (Tile 45), Salt truck (Tile 70)
```

**Tileset palette per leg theme**:
- Mountain Road: Snow white, slate gray, pine green, frostbite blue
- Country Road: Asphalt black, cornfield yellow, telephone-pole brown, sunset orange
- Lift Cable: Sky blue, cable steel gray, distant mountain purple, rust red on grips

**Design rules specific to legs**:
- No wave-based gating — combat is optional within hazard avoidance
- One named one-time encounter NPC per leg minimum
- One mid-leg cache or shop minimum (creates an incentive to engage rather than sprint)
- Defeat respawns at entrance, not at last region save
- Fast-travel between region endpoints unlocks ONLY after the player has crossed the leg in both directions
- The same scene file is loaded for both travel directions; spawn anchors named `entrance_west` and `entrance_east`

**Traversal Leg vs Mission Level — at a glance**

| Aspect | Mission Level (Street/Cathedral/Sewer) | Traversal Leg |
|--------|----------------------------------------|---------------|
| Primary purpose | Wave-based combat encounter | Travel between overworld regions |
| Wave gating | Yes — clear to advance | No — encounters are placed |
| Boss arena | Yes — final wave | No — bosses live in regions, not legs |
| Defeat behavior | Return to overworld at POI entrance | Return to leg entrance side |
| Save behavior | Auto-save on completion | Auto-save on first arrival at far side |
| Bidirectional re-entry | Re-fight on revisit | Persistent state on revisit |
| One-time encounters | Rare | Common (2-4 per leg) |

---

## Wave-Based Encounter Design

Enemies appear in sequential waves as the player advances. Each wave must be cleared before the next spawns.

### Wave Design Pattern

| Wave | Purpose | Enemies | Difficulty | Reward |
|------|---------|---------|------------|--------|
| Wave 0 (Entrance) | Safe zone, recovery | None | None | — |
| Wave 1 (Tutorial) | Teach one enemy type | 1 type, 1-2 enemies | Easy | Item drop or passage opens |
| Wave 2 (Advancement) | New type or duplicated | 1-2 types, 2-3 enemies | Medium | Ammo cache or ladder access |
| Wave 3 (Complex) | Mix of prior types | 2-3 types at different heights | Hard | Boss room passage |
| Wave Boss (Final) | All mechanics tested | Elite enemy or coordinated group | Intense | Massive XP, cash, level exit |

### Full Example: Street Level (Act 1, Easy)

```
Wave 0: ENTRANCE
   [No enemies]
   Location: (0, 1)
   Player recovers and prepares.
   
Wave 1: GROUND PATROL
   2x StreetBrute at ground level
   Location: (5, 0)
   Patrol area: 3 tiles left/right
   Reward: Coins + 15 XP each
   
   [Ladder to Wave 2 opens after Wave 1 cleared]

Wave 2: ROOFTOP THREAT
   1x RazorHound on elevated platform
   Location: (15, 3)
   Pattern: Fires 3-shot pattern every 3 seconds
   Reward: Ammo box (5 rounds)
   
   [Door to Wave 3 unlocks]

Wave 3: COORDINATED ASSAULT
   1x StreetBrute at ground level
   1x RazorHound at mid-platform
   Different heights, must navigate while fighting
   Reward: Health potion + 30 XP
   
   [Boss door unlocks]

Wave Boss: ELITE ENCOUNTER
   1x Enhanced StreetBrute or RiotEnforcer
   Location: Boss arena (wide, multiple platforms)
   Extended combos, higher damage
   Reward: Level completion, return to overworld
```

### Enemy Positioning by Height

| Height | Best Enemies | Tactics |
|--------|-------------|---------|
| Ground (0) | StreetBrute, SewerCrawler | Player attacks standing; enemy chases left/right |
| Mid-Platform (1-2) | Any type, RiotEnforcer | Knockback pushes to lower level; ranged enemies zone player |
| Upper Platform (3+) | RazorHound, FloatingWatcher, SmokeMystic | Player must climb or use ranged; high-ground advantage |
| Narrow Passage (<2 tiles wide) | SewerCrawler, BoneSoldier | Limited dodge room; crouch essential |

---

## Boss Arena Requirements

The final room of each level tests all mechanics introduced in prior waves.

### Design Rules

1. **Multiple elevation levels** — Boss fights across 3+ heights
2. **Platforms for escape** — Player can reposition freely
3. **No cheap hazards** — Fair difficulty only, all dangers visible
4. **Visible attack patterns** — Nothing hidden or off-screen
5. **Adequate space** — Room to move in all directions
6. **Clear exit** — Exit door visible when boss dies

### Boss Arena Layout

```
Height 4: [RAFTERS - empty, observation point]
Height 3: [UPPER PLATFORM] [GAP] [UPPER PLATFORM]
Height 2: [MID PLATFORM] [BOSS ZONE] [MID PLATFORM]
Height 1: [LOWER PLATFORMS] [EXIT DOOR]
Height 0: [GROUND - narrow, dangerous]

Boss Position: Center, fights at multiple heights
Player Tactics: Use high ground, ladder for escape, corner boss at edges
```

---

## Environmental Hazards

### Spike Traps
```
[SPIKE][SPIKE][SPIKE]
```
- **Use**: Consequence for falling, adds urgency to platforming
- **Damage**: 1-2 hits
- **Avoidance**: Take specific path, crouch over them

### Water (Toxic/Deep)
```
[~WATER~][~WATER~][~WATER~]
```
- **Use**: Impassable boundary, must use platforms/ladders above
- **Damage**: 1 hit if touched, forces respawn at safe spot

### Moving Platforms
```
[PLATFORM-MOVING] ← → [PLATFORM-MOVING]
```
- **Use**: Timing challenge, adds vertical difficulty
- **Pattern**: Predictable, consistent speed

### Narrow Beams
```
[=NARROW=] [GAP] [=NARROW=]
```
- **Use**: Precision jumping, high-risk area
- **Tactics**: Walk slowly, crouch to maintain balance

---

## Item Placement Strategy

Place pickups where they create risk/reward decisions.

### Health Potions
- **Location**: After tough wave, before boss
- **Height**: At player spawn level (safe, accessible)
- **Strategy**: Visible but requires defeating enemies to reach

### Ammo Boxes
- **Location**: Above difficult ranged enemy
- **Height**: Elevated, requires platforming
- **Strategy**: Reward for overcoming vertical challenge
- **Quantity**: 5-10 rounds per box

### Cash/Coins
- **Location**: Scattered throughout level
- **Height**: Mix of easy and hard-to-reach
- **Strategy**: Incentivize exploration of all paths

### Rare Items (Keys, etc.)
- **Location**: Hidden in optional areas off main path
- **Height**: Requires curiosity and extra platforming
- **Strategy**: Reward for thorough players

---

## Common Mistakes to Avoid

- **Too many simultaneous enemies** — Stick to 2-3 max on screen
- **Random hazards** — All dangers must be visible and learnable
- **Unfair knockback** — Pushes should feel earned, not cheap
- **Ladder spam** — Use ladders purposefully, not as filler
- **No vertical variety** — Include 3+ distinct height levels
- **Cramped spaces** — Give player room to maneuver
- **No feedback** — Make victories feel earned with clear rewards
- **Invisible walls or floating platforms** — All geometry must be visually grounded
- **Spawned enemies overlapping** — Each enemy needs its own space

---

## Boss Fight Design

Boss fights are the climactic encounters of Protection Racket. Every boss is a named character with souls-style presentation.

### Boss UI Elements

- **Boss Name**: Displayed in large 8-bit text at the top of the screen when the fight begins
- **Boss Health Bar**: A wide bar spanning most of the screen width, positioned below the name
- **Phase Indicators**: Visual notches on the health bar showing phase transition thresholds
- **The bar depletes left-to-right as the boss takes damage**

### Boss Arena Integration

Boss arenas are the final wave of each level. They follow the standard boss arena requirements (multiple elevations, escape platforms, fair design) with these additions:

- Boss entrance is dramatic — brief pause, name appears, health bar fills
- Music changes to a boss-specific combat track
- Exit door is visible but locked until boss is defeated
- No regular enemies spawn during boss fights (1v1 focus, or 1v1 + dog ally)

### Boss Phases

Higher-difficulty bosses have multiple phases:

| Phase | HP Threshold | Changes |
|-------|-------------|---------|
| Phase 1 | 100%–66% | Base moveset, learning period |
| Phase 2 | 66%–33% | New attacks added, increased speed |
| Phase 3 | 33%–0% | Full moveset, aggressive, minimal recovery |

### Dog Companion in Boss Fights

If Charlie has the monster dog (post-sabbatical):
- The dog fights alongside Charlie autonomously
- Dog draws boss aggro periodically, creating openings
- Dog cannot be permanently killed by bosses (retreats at low HP)
- Boss HP is NOT adjusted for dog presence — it's a reward for finding the secret
