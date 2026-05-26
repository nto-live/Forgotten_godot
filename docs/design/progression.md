# Progression & Content

## Core Gameplay Loop

1. Player explores the city overworld
2. Player discovers a Point of Interest (Business/Cathedral/Sewer)
3. Entering a POI loads a side-scrolling combat stage
4. Player defeats enemies, earns XP, cash, and item drops
5. Player exits the stage (green platform exit point)
6. Progress autosaves
7. Player unlocks new weapons, items, stats, and areas
8. Player continues expanding control over the city

---

## Player Stats

Charlie has RPG-style stats that persist across sessions:

```csharp
int level;        // Starting: 1
int xp;           // Starting: 0
int xpToNextLevel;
int life;         // Starting: 10
int maxLife;      // Starting: 10
int ammo;         // Starting: 20
int maxAmmo;      // Starting: 20
int cash;         // Starting: 0
```

| Stat | Starting Value | Source |
|------|---------------|--------|
| Level | 1 | Unlimited scaling |
| XP | 0 | Earned from enemies, quests |
| Life | 10 HP | Base health pool |
| Ammo | 20 | Base ammo pool |
| Cash | 0 | From enemies and pickups |

> **Max Life is not capped at 10.** The starting maximum is 10, but Charlie can permanently raise it through level-ups, the Cake Quest, Heart Container drops, and Charlie's Sabbatical. There is no design-imposed upper bound — late-game Charlie is expected to carry a substantially larger health pool than a fresh playthrough. The same applies to Max Ammo. See the *Max Life Sources* table below for the full list.

### Max Life Sources

| Source | Effect | Notes |
|--------|--------|-------|
| Starting value | 10 HP | Base pool at New Game |
| Level-up | +1 Max Life per level | Unlimited level scaling |
| Cake Quest | +1 Max Life | One-time, requires Flour Bag + Woman NPC |
| Heart Container drop | +1 Max Life | 25% drop chance from eligible enemies |
| Charlie's Sabbatical | +3 Max Life | One-time hidden reward |

Current Life always heals to the new Max Life when any of these upgrades is applied.

---

## Level-Up Rules

When Charlie levels up:

- Level increases by 1
- Max Life increases by +1 (no cap)
- Max Ammo increases by +1 (no cap)
- Life restores to max (full HP)
- Ammo restores to max (full ammo)
- XP requirement scales by 1.1x (10% increase per level)

---

## Items & Pickups

### Pickup Types

| Item | Effect | Rarity |
|------|--------|--------|
| Health Bottle | +5 HP | Common |
| Ammo Box | +10 Ammo | Common |
| Coin | +1 Cash | Common |
| Cash Bag | +5 Cash | Uncommon |
| Flour Bag | +5 Cash, +10 XP | Rare |
| Key Item | Unlocks gated POI | Quest |

### Pickup Mechanics

- Auto-pull toward player at 10m range (speed: 8 m/s)
- Float animation for visual appeal
- Disappear on collection with feedback sound
- XP/cash immediately applied on pickup

---

## Inventory System

The player can open an inventory screen (press I). Inventory displays:

- Level
- Life (current / max)
- Ammo (current / max)
- XP (current)
- XP needed for next level
- Cash total
- Held items
- Unlocked weapons

### Suggested Items

- Fedora
- Booze bottle
- Magazine
- Automatic weapon
- Rocket launcher
- Golden key
- Flour bag

---

## Difficulty Curve by Act

### Act 1: Establishing Control (Easy) — Uptown

| POI | Grid Position | Type |
|-----|---------------|------|
| Luciano's Brothel | (R0,C1) | Street |
| Gino's Restaurant | (R0,C3) | Street |
| Dock Workers | (R1,C7) | Street |
| Tailor's Workshop | (R0,C2) | Street |
| Rooftop Garden | (R0,C4) | Street |

### Act 2: Business Expansion (Medium) — Midtown & East

| POI | Grid Position | Type |
|-----|---------------|------|
| Harbor Storage | (R0,C7) | Street |
| Club Nero | (R1,C2) | Street |
| Underground Garage | (R1,C4) | Street |
| Seaside Club | (R1,C6) | Street |
| Warehouse | (R2,C4) | Street |
| Pawn Shop | (R3,C2) | Street |
| Bridge Tollhouse | (R0,C6) | Pass |
| Barber's Basement | (R1,C1) | Street |
| Printing Press | (R1,C3) | Street |
| Radio Station | (R1,C5) | Street |
| Tenement Rooftop | (R2,C1) | Street |
| Bookmaker's Office | (R2,C2) | Street |
| Bakery Cellar | (R2,C3) | Street |
| Wine Cellar | (R3,C1) | Street |
| Laundromat | (R3,C3) | Street |
| Subway Entrance | (R3,C4) | Pass |

### Act 3: Securing Territory (Hard) — West & South

| POI | Grid Position | Type |
|-----|---------------|------|
| THE CATHEDRAL | (R2,C0) | Cathedral |
| Police Station | (R0,C5) | Cathedral |
| Tenement Block | (R1,C0) | Street |
| Basement Speakeasy | (R3,C0) | Sewer |
| Nightclub | (R3,C5) | Street |
| Smugglers Den | (R3,C7) | Street |
| Sewer Access | (R4,C4) | Sewer |
| Abandoned School | (R2,C5) | Cathedral |
| Factory Floor | (R2,C6) | Street |
| Dock Tunnel | (R2,C7) | Pass |
| Alley Gym | (R3,C6) | Street |
| Scrapyard Office | (R4,C1) | Street |
| Condemned Apartments | (R4,C2) | Street |
| Chemical Plant | (R4,C5) | Street |
| Rail Underpass | (R4,C6) | Pass |
| Sewer Overflow | (R5,C0) | Sewer |
| Abandoned Depot | (R5,C2) | Street |

### Act 4: Final Showdown (Very Hard) — South Industrial

| POI | Grid Position | Type |
|-----|---------------|------|
| Junkyard | (R4,C0) | Street |
| Tenement Basement | (R4,C3) | Street |
| Shipyard | (R4,C7) | Street |
| Foundry | (R5,C1) | Street |
| Rail Yard | (R5,C4) | Sewer |
| Coal Yard | (R5,C3) | Street |
| Dry Dock | (R5,C5) | Street |
| Cargo Terminal | (R5,C6) | Street |
| **Coastal Fortress** | **(R5,C7)** | **FINAL BOSS** |

---

## Enemy Spawn Strategy by Act

### Act 1 (Easy)

- StreetBrute: 1–2 per level
- RazorHound: 1 per level

### Act 2 (Medium)

- StreetBrute: 2–3 per level
- RazorHound: 2 per level
- RiotEnforcer: 1–2 per level

### Act 3 (Hard)

- RiotEnforcer: 2–3 per level
- BoneSoldier: 2–3 per level
- SmokeMystic: 1–2 per level
- SewerCrawler: 2–3 in sewer levels

### Act 4 (Very Hard)

- All enemy types present
- Mixed groups of 5–7 per encounter
- Boss variant (Floating Watcher swarm or enhanced mob)

### Enemy Rewards Reference

| Enemy | HP | Damage | Speed | XP | Cash |
|-------|-----|--------|-------|-----|------|
| Street Brute | 3 | 1 | 2 m/s | 10 | 5 |
| Riot Enforcer | 3 | 2 | 1.5 m/s | 15 | 8 |
| Razor Hound | 2 | 1 | 4 m/s | 12 | 6 |
| Bone Soldier | 4 | 2 | 2 m/s | 14 | 7 |
| Smoke Mystic | 2 | 1 | 0 (teleports) | 13 | 9 |
| Sewer Crawler | 2 | 1 | 3.5 m/s | 11 | 5 |
| Floating Watcher | 2 | 1 | 2 m/s (hovering) | 13 | 6 |

---

## NPC: The Woman

### Appearance

- Dark hair
- Glasses
- Small overworld sprite (16x16)

### Location

- Central Park (R0,C0) — the starting safe zone

### Behavior

- Randomly appears on walkable tiles
- Heals Charlie on contact (+5 HP)
- If Charlie is already healed, grants +50 XP
- If Charlie has flour, triggers Cake Quest
- Can interact multiple times (reusable)
- Dialogue: 3-line sequence ("Hello darling, you look like you could use some rest...")
- Interaction: Press E to talk

---

## Cake Quest

### Trigger

Player finds a Flour Bag pickup in a level and brings it to the Woman NPC.

### Sequence

1. Charlie gives her the flour
2. They bake a cake together
3. Charlie receives permanent upgrades

### Rewards

- +1 Max Life
- +1 Max Ammo
- Full restore (HP and Ammo)
- +200 XP
- Special title/status reward

### Tone

Sincere, strange, funny, romantic, human.

---

## The Crucifix Quest

### Overview

Father Dominic, the priest at The Cathedral (grid position 0, 2), lost a sacred crucifix somewhere in the city. If Charlie finds it and returns it, the priest rewards him with the Sewer Key — unlocking the sewer district for exploration.

### Item: The Crucifix

A silver crucifix with a gold center piece. Spawns in hard or very hard difficulty levels, specifically in Cathedral or Street type levels. Appears on the highest platform in the level with a "✝" indicator. Finding it requires exploring the more challenging content.

- **Spawn chance**: 30% in hard/very_hard difficulty levels
- **Location**: Highest platform in the level (hard to reach)
- **Indicator**: "✝" floating above the item

### Item: The Sewer Key

A rusty iron key that unlocks the sewer district entrances. Once obtained, the player can enter sewer POIs that were previously locked.

### Quest Flow

1. Player encounters Father Dominic at The Cathedral
2. Priest mentions losing the sacred crucifix somewhere "challenging"
3. Player finds the crucifix in a hard difficulty level (look for the "✝" indicator)
4. Player returns to Father Dominic with the crucifix
5. Priest gives the Sewer Key as a reward
6. Sewer district POIs become accessible

### Dialogue Options

**Before obtaining crucifix:**
- "I lost a sacred crucifix somewhere in the city."
- "If you find it, bring it to me. I have a reward."
- "It should be somewhere... challenging. Perhaps a hard location."

**After obtaining crucifix:**
- "Ah! The sacred crucifix! You found it!"
- "This is a miracle. Take this — it opens the sewer gates."
- "May the Lord watch over you in the darkness below."

**After completing quest:**
- "May God bless your journey, my child."
- "The sewers hide many secrets... and dangers."
- "Be careful in the darkness below."

### Rewards

- **Sewer Key**: Unlocks sewer district POIs for entry
- **Reduced threat**: Clearing this quest also reduces the threat level at The Cathedral POI

### Design Intent

- Encourages players to explore harder content to find the item
- Thematically connects the cathedral (religious) with sewers (darkness/danger)
- Provides a meaningful reason to visit the priest beyond flavor dialogue
- Sewer key creates progression gating — player must complete this quest before accessing sewer content

---

## UI / HUD

### HUD Elements Displayed

- LIFE (current / max)
- AMMO (current / max)
- XP (current progress)
- NEXT (XP needed for next level)
- CASH (total)
- Inventory icons (equipped items)

### Style

- 8-bit font
- Simple block frame
- Limited colors
- No modern gradients
- Clear contrast

### Key UI Screens

- **Main Menu**: New Game / Continue / Quit
- **Pause Menu**: ESC key pauses in all modes
- **Inventory**: Press I to view stats and items
- **Dialogue**: Press E to talk to NPCs
- **Level Clear**: Shows stats, autosaves, returns to overworld
- **Defeat Screen**: Retry / Quit options

---

## Save System

### Autosave Triggers

- After clearing a side-scrolling stage
- After completing a quest
- After gaining a major item
- After level up

### Stored Data

- Current overworld position
- Player Level
- Current XP
- Max Life / Current Life
- Max Ammo / Current Ammo
- Cash total
- Inventory (held items)
- Unlocked POIs
- Completed POIs
- Active weapons
- Quest state
- Completed quests
- Cleared levels

### Save Location

- Windows: `%APPDATA%/protection_racket_save.json`
- Mac/Linux: `Application.persistentDataPath` + filename

---

## Dog Companion Progression

Charlie can adopt a stray dog that grows alongside him.

### Growth Phases

| Phase | Trigger | Size | Combat Role |
|-------|---------|------|-------------|
| Puppy | Adopted from overworld | Small | None — cosmetic, follows Charlie |
| Adult | After clearing 5+ POIs | Medium | Barks at enemies (minor distraction) |
| Monster | After Charlie's Sabbatical | Large | Autonomous combat ally, heavy damage + knockback |

### Monster Dog Stats (Post-Sabbatical)

- High HP (comparable to a mid-tier boss)
- Attacks nearest enemy autonomously
- Heavy knockback on melee strikes
- Cannot be directly controlled by the player
- Cannot die permanently (retreats at low HP, returns next level)

---

## Charlie's Sabbatical (Hidden Mechanic)

A missable, non-obvious secret that dramatically changes the late game.

### Trigger Requirements (ALL must be met)

1. Specific rare items collected (hidden in optional level areas)
2. Relationships built with key NPCs (through dialogue choices and side quests)
3. Dog companion adopted
4. A specific hidden interaction triggered (not telegraphed — requires experimentation)

### Rewards on Return

| Reward | Details |
|--------|---------|
| Stat boost | Permanent +3 Max Life, +5 Max Ammo |
| Machine Gun | New weapon — high fire rate, large ammo capacity, moderate damage per shot |
| Monster Dog | Dog companion evolves into aggressive combat ally |
| Changed world | Overworld may have shifted (bandits advanced, new threats appeared) |

### Design Intent

- Rewards thorough, curious players who explore everything
- NOT obvious how to trigger — requires experimentation and NPC relationship building
- Fundamentally changes late-game power dynamic
- Makes Charlie feel like a true mob boss returning to reclaim his empire

---

## Machine Gun (Post-Sabbatical Weapon)

| Stat | Value |
|------|-------|
| Damage per shot | 1 |
| Fire rate | Rapid (holds Z for continuous fire) |
| Ammo capacity | 50 (separate from pistol ammo) |
| Ammo refill | Found in levels as "MG Ammo Box" pickups |
| Knockback | Light per shot, but sustained fire pushes enemies back |
| Availability | Only after completing Charlie's Sabbatical |

---

## Game Over Conditions

### Standard Death

- Charlie's HP reaches 0 → Defeat Screen → Retry or Quit
- No permanent consequence; retry from last save

### Permanent Game Over: The Woman Dies

- If the Woman NPC is permanently killed (kidnapped and not rescued in time), the game ends
- Charlie "dies of depression" — a unique game-over cutscene plays
- This is the ONLY permanent game-over condition
- Creates urgency to manage bandit threat levels and protect the park
