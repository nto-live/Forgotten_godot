# Protection Racket - Godot 4 Port

## Overview
This is a port of the Unity "Protection Racket" project to Godot 4.3.
The game is a Zelda II-style action RPG set in a gritty urban world.

## Architecture

### Game Modes
- **Overworld**: Top-down city exploration with grid-based map
- **Side-Scroller Levels**: Zelda II-style combat with wave-based encounters

### Core Systems (Autoloads)
- `GameManager` - Scene management, pause, global state
- `AudioManager` - Music and SFX playback (playlist system)
- `SaveManager` - JSON-based save/load
- `GameConfig` - All tuning constants in one place

### Music System
The AudioManager uses a sequential playlist that loops through all gameplay tracks:
1. `d_CR5893`
2. `d_CR5956`
3. `d_CR6019`
4. `d_CR6022`
5. `d_CR6091`

Tracks play one after another and loop back to the start. The `Victory` track is **not** in the playlist — it only plays on level clear, after which the playlist resumes automatically. No per-screen or per-level music overrides; the playlist provides continuous background music throughout the game.

### Player Systems
- `PlayerSideScroller` - CharacterBody2D with jump, crouch, climb, knockback
- `PlayerOverworld` - Top-down movement for city exploration
- `PlayerCombat` - Melee, ranged, and voice attacks
- `PlayerStats` - Level, HP, ammo, XP, cash, inventory
- `DogCompanion` - Three-phase companion (Puppy → Adult → Monster)

### Combat
- **Melee (X)** - Close range, directional knockback
- **Ranged (Z)** - Projectile, uses ammo
- **Sonic Cry (V)** - AoE damage + knockback, 15s cooldown
- **Operatic Scream (B)** - AoE damage + stun, 8s cooldown
- **Machine Gun (Z hold)** - Post-sabbatical rapid fire

### Enemy Types
| Enemy | HP | Speed | Location |
|-------|-----|-------|----------|
| Street Brute | 3 | Fast charge | Street |
| Riot Enforcer | 5 | Slow | Street |
| Razor Hound | 2 | Very fast | Street |
| Bone Soldier | 4 | Moderate | Cathedral |
| Smoke Mystic | 3 | Slow/ranged | Cathedral |
| Sewer Crawler | 2 | Fast | Sewer |
| Floating Watcher | 3 | Flying | Cathedral |

### Hidden Mechanic: Charlie's Sabbatical
A missable secret requiring:
1. 5 rare hidden items collected
2. 5 NPC relationship milestones
3. Dog companion adopted
4. Hidden piano interaction in cathedral

Rewards: +50% HP, +100% ammo, Machine Gun, Monster Dog upgrade.

### Level Generation
Procedural side-scrolling levels with:
- Ground and platforms at varying heights
- Ladders connecting platforms
- Wave-based enemy spawns (difficulty-scaled)
- Random pickups (health, ammo, coins)
- Exit door (unlocked after all waves cleared)

## Input Map
| Action | Key |
|--------|-----|
| Move | WASD / Arrows |
| Jump | Space |
| Melee | X |
| Ranged | Z |
| Sonic Cry | V |
| Operatic Scream | B |
| Crouch | Left Ctrl |
| Interact | E |
| Pause | Escape |

## Asset Notes
Sprite assets from the Unity project are in `Assets/Sprites/`.
These need to be imported into Godot's resource system.
Audio files should be placed in `audio/music/` (.ogg) and `audio/sfx/` (.wav).

## What's Ported
- ✅ All game configuration constants
- ✅ Player movement (side-scroller + overworld)
- ✅ Full combat system (melee, ranged, voice attacks)
- ✅ Enemy AI base + all 7 enemy types
- ✅ Boss enemy system with phase transitions
- ✅ Wave-based level progression
- ✅ Procedural level generation
- ✅ Overworld grid map generation
- ✅ Dog companion (3 phases)
- ✅ Charlie Sabbatical hidden mechanic
- ✅ NPC interaction system
- ✅ Save/Load system
- ✅ HUD, Main Menu, Defeat Screen
- ✅ Camera management
- ✅ Audio management

## What Needs Manual Work
- Sprite import settings and animation setup
- Audio file creation/placement
- Fine-tuning physics values for Godot's engine
- Additional boss-specific scripts
- Dialogue UI implementation
- Overworld POI interaction polish
