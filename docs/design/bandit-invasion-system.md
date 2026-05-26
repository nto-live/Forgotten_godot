# Bandit Invasion System

## Overview

The Bandit Invasion System creates dynamic threat across the overworld by tracking threat levels at each Point of Interest (POI), spawning bandit waves from screen edges, and escalating difficulty over time. This system integrates with the screen-based overworld grid (8×6 screens) and POI systems to create urgency and strategic decision-making for the player.

---

## Core Mechanics

### Threat Level Progression

Each POI has a threat level ranging from **0.0 (safe)** to **5.0 (maximum danger)**:

| Threat Range | Color | Tier | Boss Difficulty | Description |
|--------------|-------|------|-----------------|-------------|
| 0.0 - 0.99 | White | 0 | None | Safe, cleared |
| 1.0 - 1.99 | Light Gray | 1 | Easy | Minor threat building |
| 2.0 - 2.99 | Yellow | 2 | Medium | Moderate threat |
| 3.0 - 3.99 | Orange | 3 | Hard | Serious threat |
| 4.0 - 4.99 | Red | 4 | Very Hard | Critical threat |
| 5.0+ | Red + "!" | 5 | Nearly Impossible | Maximum danger |

### Threat Escalation

- Threat increases automatically every **30 seconds** (configurable)
- Each escalation adds **0.1** to the threat level (configurable)
- Only POIs with threat > 0 escalate (cleared POIs stay at 0)
- Escalation can be paused for testing or story moments

### Clearing POIs

- When the player defeats a boss at a POI, threat resets to **0.0 (white)**
- Bandit waves stop targeting that POI
- Visual indicators return to white/safe color
- Woman NPC is rescued if she was held at that location

---

## Visual Indicators

### POI Threat Markers

- Each POI displays a colored marker indicating current threat level
- Color smoothly interpolates between threat tiers
- Markers pulse at high threat levels for visibility

### Exclamation Markers

- "!" indicator appears above POIs at threat level 5.0
- Pulses/flashes to draw player attention
- Indicates maximum danger and nearly impossible boss

### Bandit Sprites

- Bandit sprites spawn from screen edges
- March toward threatened POI markers
- Visible on overworld as they approach
- Destroyed when reaching target or killed by player

---

## Wave Spawning

### Spawn Behavior

- Waves spawn every **15 seconds** (configurable)
- Bandits spawn from random screen edges (top, right, bottom, left)
- Each wave targets POIs with threat > 0
- Number of bandits scales with threat level (more bandits at higher threat)

### Spawn Locations

- Bandits spawn **20 world units** from camera edge (configurable)
- Spawn position randomized along the edge
- Move toward target POI at **2 m/s** (configurable)

### Wave Scaling

```
Bandits per wave = base count × (threat / 5.0)
```

Example: At threat 2.5, spawn 50% of base bandit count

---

## Boss Spawning

### Boss Spawn Conditions

- Bosses spawn at POIs with threat **≥ 4.0 (red level)**
- **30% chance** per wave at high threat (configurable)
- Boss difficulty corresponds to threat tier (0-5)

### Boss Difficulty Tiers

| Tier | Threat Range | Difficulty | Characteristics |
|------|--------------|------------|-----------------|
| 0 | 0.0 - 0.99 | None | No boss |
| 1 | 1.0 - 1.99 | Easy | Single phase, slow attacks |
| 2 | 2.0 - 2.99 | Medium | Two phases, moderate speed |
| 3 | 3.0 - 3.99 | Hard | Multi-phase, fast attacks |
| 4 | 4.0 - 4.99 | Very Hard | Aggressive, tight windows |
| 5 | 5.0+ | Nearly Impossible | Full moveset, minimal recovery |

### Boss Prefab Array

The system requires **5 boss prefabs** in the `bossPrefabs` array:
- Index 0: Easy boss (tier 1)
- Index 1: Medium boss (tier 2)
- Index 2: Hard boss (tier 3)
- Index 3: Very Hard boss (tier 4)
- Index 4: Nearly Impossible boss (tier 5)

---

## Woman NPC Kidnapping

### Kidnapping Mechanics

- Woman can be kidnapped when **any POI reaches threat 4.0+**
- **30% chance** per high-threat escalation
- She's held at the **highest-threat POI** on the map
- Only one kidnapping can occur at a time

### Rescue Mechanics

- Clearing the POI where she's held rescues her
- She returns to Central Park (grid 0,0) after rescue
- Player receives notification of rescue

### Game Over Condition

- If Woman is **permanently killed**, the game ends
- Charlie dies of depression (per design doc)
- This creates urgency to manage threat levels

---

## Integration with Existing Systems

### OverworldGrid.cs

BanditInvasion uses `OverworldGrid` to:
- Identify POI locations (grid coordinates)
- Convert grid positions to world positions for spawning
- Track which cells have POIs

### PointOfInterest.cs

When player enters a POI:
1. Query `BanditInvasion.GetPOIThreatTier(col, row)`
2. Pass threat tier to level loading logic
3. Spawn appropriate boss based on tier

Example integration:
```csharp
BanditInvasion invasion = FindObjectOfType<BanditInvasion>();
if (invasion != null)
{
    Vector2Int gridPos = overworldGrid.WorldToGrid(transform.position);
    int threatTier = invasion.GetPOIThreatTier(gridPos.x, gridPos.y);
    // Pass threatTier to LevelManager
}
```

### Level.cs

When boss is defeated:
1. Get POI grid position from level data
2. Call `BanditInvasion.ClearPOIThreat(col, row)`
3. Reset threat to 0 and stop waves

Example integration:
```csharp
BanditInvasion invasion = FindObjectOfType<BanditInvasion>();
if (invasion != null)
{
    invasion.ClearPOIThreat(poiCol, poiRow);
}
```

### OverworldManager.cs

Initialize BanditInvasion on overworld scene load:
```csharp
BanditInvasion invasion = FindObjectOfType<BanditInvasion>();
if (invasion != null)
{
    Debug.Log("[OverworldManager] BanditInvasion system active");
}
```

---

## Public API Reference

### Threat Management

```csharp
// Clear threat at a POI (call when boss defeated)
void ClearPOIThreat(int col, int row)

// Manually set threat level (for testing/scripting)
void SetPOIThreat(int col, int row, float threatLevel)

// Get current threat level (0.0 - 5.0)
float GetPOIThreat(int col, int row)

// Get threat tier (0-5 integer)
int GetPOIThreatTier(int col, int row)

// Get threat description for UI
string GetThreatDescription(float threat)

// Get boss difficulty name for UI
string GetBossDifficultyName(int threatTier)
```

### Wave Management

```csharp
// Enable/disable automatic threat escalation
void SetThreatEscalationEnabled(bool enabled)

// Clear all active bandit sprites
void ClearAllBandits()

// Force spawn wave at specific POI (testing)
void ForceSpawnWaveAt(int col, int row, int banditCount)

// Get number of active bandits
int GetActiveBanditCount()
```

### Query Methods

```csharp
// Get POI with highest threat
Vector2Int GetHighestThreatPOI()

// Get all POIs above a threat threshold
List<Vector2Int> GetPOIsAboveThreat(float minThreat)

// Check if woman is kidnapped
bool IsWomanKidnapped()

// Get POI where woman is held
Vector2Int GetKidnappingPOI()
```

---

## Setup Instructions

### 1. Unity Editor Setup

1. Create a new GameObject in Overworld scene: `BanditInvasionManager`
2. Attach `BanditInvasion.cs` script
3. Assign references:
   - `overworldGrid`: Reference to OverworldGrid component
   - `playerTransform`: Reference to player transform (auto-found if null)

### 2. Create Bandit Prefab

1. Create a simple sprite GameObject with:
   - SpriteRenderer (bandit sprite)
   - Collider2D (for player interaction)
2. Save as prefab: `BanditSprite.prefab`
3. Assign to `banditPrefab` field

### 3. Create Threat Indicator Prefabs

1. Create a simple colored sprite (circle or marker)
2. Add SpriteRenderer component
3. Save as prefab: `ThreatIndicator.prefab`
4. Assign to `threatIndicatorPrefab` field

5. Create exclamation mark sprite
6. Save as prefab: `ExclamationMarker.prefab`
7. Assign to `exclamationPrefab` field

### 4. Create Boss Prefabs

Create 5 boss prefabs with increasing difficulty:
1. `BossEasy.prefab` (tier 1)
2. `BossMedium.prefab` (tier 2)
3. `BossHard.prefab` (tier 3)
4. `BossVeryHard.prefab` (tier 4)
5. `BossImpossible.prefab` (tier 5)

Assign to `bossPrefabs` array in order.

### 5. Configure Parameters

Adjust these values in the Inspector:
- `threatIncreaseInterval`: Time between escalations (default: 30s)
- `threatIncreaseAmount`: Threat added per interval (default: 0.1)
- `waveSpawnInterval`: Time between waves (default: 15s)
- `banditsPerWave`: Base bandit count (default: 3)
- `banditMoveSpeed`: Movement speed (default: 2 m/s)
- `bossSpawnChance`: Boss spawn probability (default: 0.3)

---

## Testing & Debug

### Debug Hotkeys (BanditInvasionIntegration.cs)

- **F1**: Set random POI to high threat (4.5)
- **F2**: Clear all threats
- **F3**: Toggle threat escalation on/off
- **F4**: Display threat status in console
- **F5**: Clear all active bandits

### Manual Testing

```csharp
BanditInvasion invasion = FindObjectOfType<BanditInvasion>();

// Set specific POI to high threat
invasion.SetPOIThreat(3, 2, 4.5f);

// Check threat status
float threat = invasion.GetPOIThreat(3, 2);
int tier = invasion.GetPOIThreatTier(3, 2);

// Pause escalation for testing
invasion.SetThreatEscalationEnabled(false);

// Force spawn wave
invasion.ForceSpawnWaveAt(3, 2, 5);
```

---

## Performance Considerations

### Optimization Tips

1. **Bandit Pooling**: Consider object pooling for bandit sprites if many spawn
2. **Update Frequency**: Visual indicators update every frame; consider reducing frequency
3. **Threat Calculation**: Threat levels cached in dictionary for fast lookup
4. **Cleanup**: Destroyed bandits automatically removed from active list

### Expected Load

- **48 screens** maximum (8×6 grid), POIs distributed within screens
- **~10-20 active bandits** typical
- **48 threat indicators** (one per POI)
- **~5 exclamation markers** at high threat

---

## Future Enhancements

### Potential Additions

1. **Bandit Patrols**: Bandits patrol roads instead of just marching to POIs
2. **Player Combat**: Allow player to fight bandits on overworld
3. **Threat Decay**: Threat slowly decreases over time if player stays near POI
4. **Dynamic Spawn Points**: Bandits spawn from specific map edges based on POI location
5. **Wave Variety**: Different bandit types with varied behavior
6. **Audio Cues**: Warning sounds when threat escalates
7. **Minimap Integration**: Show threat colors on minimap
8. **Save/Load**: Persist threat levels across game sessions

---

## Troubleshooting

### Common Issues

**Bandits not spawning:**
- Check `banditPrefab` is assigned
- Verify `playerTransform` is found
- Ensure POIs have threat > 0

**Threat not escalating:**
- Check `enableThreatEscalation` is true
- Verify `threatIncreaseInterval` is reasonable
- Ensure POIs initialized correctly

**Visual indicators not showing:**
- Check `threatIndicatorPrefab` is assigned
- Verify prefab has SpriteRenderer component
- Ensure indicators created in InitializePOIThreats()

**Bosses not spawning:**
- Check `bossPrefabs` array has 5 entries
- Verify threat level ≥ 4.0
- Increase `bossSpawnChance` for testing

---

## Design Philosophy

The Bandit Invasion System creates **strategic tension** by:

1. **Time Pressure**: Threat escalates automatically, forcing player to act
2. **Spatial Strategy**: Player must prioritize which POIs to clear first
3. **Risk/Reward**: Higher threat = harder boss but more urgent to clear
4. **Narrative Stakes**: Woman kidnapping adds emotional weight
5. **Visual Feedback**: Color-coded threats provide clear information at a glance

This system transforms the overworld from a static map into a **dynamic, living threat** that responds to player actions and creates emergent gameplay moments.
