# Car System Design

## Overview

The parked car is an interactive environmental element that players can use as a temporary vehicle. It provides tactical advantages but has a limited lifespan.

---

## Car Behavior

### Entry & Exit
- Player can hop in by pressing the interact key when overlapping the car
- Player exits the car by pressing the same interact key while inside
- When occupied, the car moves with the player's input
- When vacated, the car remains stationary at its exit location

### Durability
- The car takes **3 hits** before exploding
- Each hit reduces HP by 1
- Visual damage indicators appear as HP decreases (e.g., smoke, sparks, dents)
- At 0 HP, the car explodes with a satisfying effect

### Collision with NPCs
- **Lethal contact**: Hitting NPCs with the car kills them instantly
- **Permanent death**: NPCs do not respawn — this is a permanent, irreversible consequence
- **Warning to player**: Consider adding a UI warning or confirmation before hitting an NPC to prevent accidental kills
- **Story implications**: Some NPCs may be essential to quests — design quest flags to prevent soft-locking the game

### Respawn
- When destroyed, the car respawns at a **random location** after a short delay
- Respawn locations are pre-defined valid parking spots distributed across **all overworld locations** — the Residential District, Town Square, Industrial Zone, Graveyard District, Cathedral District, School District, and the Black Market Docks
- **Random selection**: On each respawn, the game randomly selects a location from the pool — any location is possible, making the car's availability unpredictable
- Respawn time: ~10 seconds after destruction

---

## Implementation Notes

- Car collision box should be slightly larger than the sprite for easier interaction
- Add a subtle interaction prompt when player is near
- Explosion should damage nearby enemies if they are in blast radius
- Consider adding a horn sound on entry/exit for flavor

### Audio
- **Engine sound**: "Brrrr" noise that plays continuously while the car is moving
- **Volume scaling**: Sound gets louder as the car speeds up
- **Pitch variation**: Optional — pitch could also increase with speed for more realism
- **Idle hum**: Subtle low rumble when stationary but occupied