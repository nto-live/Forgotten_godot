# Cadillac Vehicle Design

The Cadillac is a large, pollution-emitting vehicle that Charlie can drive in the overworld. It serves as a powerful but dangerous mode of transportation — faster than walking but with significant risks to NPCs.

---

## Overview

| Property | Value |
|----------|-------|
| **Type** | Drivable vehicle (overworld only) |
| **Size** | 2×1 overworld tiles (64×32 pixels) |
| **Speed** | 1.3× Charlie's walking speed (approximately 83 pixels/second vs 64 pixels/second) |
| **Health** | Invincible (indestructible) |
| **Pollution** | Active while running — smoke particles from rear exhaust |

---

## Acquisition

### Finding the Cadillac

The Cadillac spawns in a fixed location in the overworld:

- **Location**: Underground Garage (R1, C4)
- **Spawn Condition**: Appears after the player first visits the Underground Garage POI
- **Visual**: Parked on a road tile adjacent to the garage entrance

### Purchase Option

The Cadillac can also be purchased from a new vendor:

- **Vendor**: "Big Tony's Used Cars" — a shady character who operates from a new POI
- **New POI Location**: South Junkyard (R4, C0)
- **Cost**: $500 (requires player to have accumulated sufficient in-game currency)
- **Purchase Trigger**: Press E when adjacent to Big Tony to open purchase dialog
- **Benefit**: Allows the player to spawn a Cadillac at any time, rather than relying on the single instance at Underground Garage

### Spawning Multiple Cadillacs

- The single instance at Underground Garage is persistent
- Purchasing from Big Tony adds an additional spawn capability
- Up to 3 Cadillacs can exist simultaneously in the overworld
- Each purchased Cadillac costs $500

---

## Controls

### Entering the Cadillac

| Input | Action |
|-------|--------|
| **E** (when adjacent) | Enter the Cadillac |

When Charlie approaches the Cadillac and presses E:
1. Charlie sprite disappears from overworld
2. Player character becomes the Cadillac (camera follows Cadillac)
3. Control scheme switches to vehicle controls
4. Smoke particle effects activate at exhaust pipe

### Driving Controls

| Input | Action |
|-------|--------|
| **Arrow Keys / WASD** | Drive in cardinal directions (up, down, left, right) |
| **E** | Exit the Cadillac |

### Exiting the Cadillac

When Charlie exits the Cadillac:
1. Cadillac comes to a stop
2. Charlie sprite appears at the driver's side door position
3. Cadillac remains parked at exit location
4. Smoke particle effects deactivate
5. Player character reverts to Charlie

### Turning

- The Cadillac rotates to face the direction of travel
- Rotation is instant (no gradual turning animation)
- Collision box rotates with the vehicle orientation

---

## Movement Physics

### Base Speed

- **Cadillac**: ~83 pixels/second (1.3× Charlie's walking speed)
- **Charlie (walking)**: ~64 pixels/second

### Acceleration

- **Acceleration rate**: 160 pixels/second²
- **Deceleration (no input)**: Friction-based slowdown at 200 pixels/second²
- **Max speed**: Achieved within ~0.5 seconds of input

### Turning Constraints

- The Cadillac can only drive in the four cardinal directions (N, S, E, W)
- No diagonal movement
- No 90-degree turns while moving — must stop, then turn
- This creates a "grid-locked" driving feel similar to early GTA games

---

## Pollution Effects

### Visual — Exhaust Smoke

- **Particle emitter**: Located at the rear of the vehicle
- **Color**: Dark gray (#4A4A4A) to light gray (#8A8A8A) gradient
- **Size**: Starts at 4×4 pixels, expands to 16×16 pixels over lifetime
- **Lifetime**: 1.5 seconds per particle
- **Spawn rate**: 3 particles per second while moving
- **Spawn rate (idle)**: 1 particle every 2 seconds while stationary but running

### Animation Behavior

- Particles drift backward relative to vehicle direction
- Slight vertical float (smoke rises)
- Random horizontal drift for organic feel
- Alpha fades out over particle lifetime

### Audio

- **Engine loop**: Low rumble sound while moving (continuous loop)
- **Engine idle**: Slower, quieter rumble when stationary
- **Exhaust pop**: Occasional backfire sound when accelerating from stop

### Environmental Effect

- Smoke particles persist briefly on screen
- Particles render at z-index below NPCs but above ground
- No collision with particles (purely visual)

---

## Collision Mechanics

### Overview

The Cadillac acts as a lethal weapon against any NPC on contact. This is a dangerous vehicle — it does not distinguish between enemies and civilians.

### Lethal Contact Rules

| Target | Outcome |
|--------|---------|
| **Bandit** | Instant kill |
| **Hostile NPC** | Instant kill |
| **Friendly NPC** | Instant kill (tragic but possible) |
| **Woman NPC** | Instant kill (game consequence: see below) |
| **Dog Companion** | Instant kill (tragic but possible) |
| **Charlie (if somehow in the way)** | Pushed aside (not harmed) |

### Kill Detection

- **Hitbox**: The Cadillac's full 2×1 tile area is lethal
- **Trigger**: Any overlap with an NPC's sprite triggers a kill
- **No cooldown**: The Cadillac kills continuously while in contact
- **Direction agnostic**: Works from any approach angle

### Game Consequences

#### Killing the Woman NPC

- The Woman NPC provides healing and quest progression
- **If killed by Cadillac**: Triggers "Tragedy in the Streets" event
- **Result**: Game enters a "Guilt" state
  - UI displays a somber message: "You killed her..."
  - No further healing available from any source
  - All friendly NPCs refuse to interact
  - Bandit threat increases by one tier across all POIs
  - Dog companion runs away (permanently leaves)
- **This is a soft Game Over** — the game continues but becomes significantly harder

#### Killing Friendly NPCs

- Other friendly NPCs (dock workers, shopkeeps) can be killed
- No game-over state, but:
  - Associated POIs become inaccessible
  - Quests tied to that NPC fail permanently
  - Background dialogue mentions the incident

### Knockback vs. Kill

- The Cadillac does not stop when it hits an NPC
- The NPC dies instantly and plays a death animation
- No momentum loss for the Cadillac

---

## NPC Fleeing Behavior

### Detection

NPCs have a "danger sense" when the Cadillac is nearby:

- **Detection radius**: 5 tiles (320 pixels) in all directions
- **Line of sight**: Not required — NPCs sense the engine vibration
- **Detection is 360°** — works from any direction

### Fleeing AI

When an NPC detects an approaching Cadillac:

1. **Immediate reaction** (0.1 seconds)
   - NPC stops current activity
   - Facial expression changes to "alarmed" (if sprite supports)
   - Audio cue: brief gasp sound

2. **Pathfinding** (begins immediately)
   - NPC calculates escape route away from Cadillac
   - Prefers roads and sidewalks (standard walkable tiles)
   - Cannot path through buildings or water

3. **Fleeing movement**
   - Speed increases to 1.5× normal walking speed
   - NPC runs directly away from the Cadillac's position
   - If blocked by obstacles, NPC attempts perpendicular escape
   - Fleeing continues until Cadillac is outside detection radius + 2 tiles buffer

### Friendly vs. Hostile Behavior

| NPC Type | Fleeing Behavior |
|----------|------------------|
| **Friendly (dock workers, shopkeeps)** | Always flee, never fight back |
| **Woman NPC** | Always flee, heads toward safe zones |
| **Bandits** | Stand their ground — do not flee |
| **Hostile NPCs** | Stand their ground — do not flee |

### Edge Cases

- **Trapped NPCs**: If an NPC cannot find a valid escape path, they panic in place (shaking animation)
- **Multiple NPCs**: Each NPC calculates individual escape paths
- **NPCs near edges**: NPCs near map edges may become trapped — they press against the barricade and shake

---

## Parking & Persistence

### Parking Behavior

When Charlie exits the Cadillac:
- Cadillac remains at exit position
- Engine shuts off (no more smoke particles)
- Cadillac is solid but non-lethal when parked (engine off)

### Respawning

- If the single Underground Garage Cadillac is somehow destroyed (not possible — invincible), it respawns after 30 seconds
- Purchased Cadillacs do not respawn if somehow destroyed

---

## UI Elements

### HUD While Driving

- **Exit prompt**: "Press E to exit" appears near vehicle when stationary
- **Speed indicator**: Small speedometer icon in corner (aesthetic only)
- **No health bar**: Cadillac is indestructible

### Interaction Prompts

- **Approaching parked Cadillac**: "Press E to drive" floats above the vehicle
- **Purchase dialog**: Standard dialog box showing Cadillac icon and cost

---

## Technical Implementation Notes

### Sprite Requirements

- Cadillac sprite: 64×32 pixels (2×1 tile), 4-directional rotation
- Exhaust smoke particle: 16×16 pixel soft circle sprite
- Big Tony sprite: Required for purchase POI

### Collision Layer

- Cadillac uses its own collision layer
- Overlaps with NPC layer but not with Player layer
- Collision shape: Rectangle matching visual sprite

### Audio Requirements

- Engine loop (moving): ~2 second loop
- Engine idle: ~3 second loop (slower tempo)
- Exhaust pop: Short ~0.3 second sample
- NPC gasp: Brief ~0.5 second sample on detection

---

## Design Philosophy

The Cadillac exists as a high-risk, high-reward traversal option. It emphasizes:

1. **Speed over safety**: Getting around the map faster, but with danger
2. **Consequence**: Killing NPCs has real, lasting effects
3. **Tension**: NPCs fleeing creates dynamic, emergent gameplay moments
4. **Aesthetic**: Pollution effects reinforce the gritty 1980s NYC setting
5. **Player choice**: Acquisition through exploration or purchase lets players choose their approach

The Cadillac should feel powerful but dangerous — a tool that solves some problems while creating others.