# Bandit Invasion System - Quick Reference

## Quick Start

### 1. Setup
The invasion system integrates with the existing overworld grid (`overworld_grid.gd`). Add a `CharlieSabbatical` node or a dedicated invasion manager node to the overworld scene.

### 2. Integration Points

**When player enters POI:**
```gdscript
var invasion_state: int = invasion_data.get(Vector2i(col, row), InvasionState.SAFE)
var threat_tier := _get_threat_tier(col, row)
# Pass threat_tier to level loading
```

**When boss defeated:**
```gdscript
invasion_data[Vector2i(col, row)] = InvasionState.SAFE
turns_unvisited[Vector2i(col, row)] = 0
zone_liberated.emit(Vector2i(col, row))
```

---

## Threat Levels

| Level | Color | Tier | Boss |
|-------|-------|------|------|
| 0.0–0.99 | White | 0 | None |
| 1.0–1.99 | Gray | 1 | Easy |
| 2.0–2.99 | Yellow | 2 | Medium |
| 3.0–3.99 | Orange | 3 | Hard |
| 4.0–4.99 | Red | 4 | Very Hard |
| 5.0+ | Red+! | 5 | Impossible |

---

## Essential API

### Threat Management
```gdscript
func clear_poi_threat(col: int, row: int) -> void     # Reset to SAFE
func set_poi_threat(col: int, row: int, level: int) -> void  # Manual set
func get_poi_threat(col: int, row: int) -> float       # Get 0.0–5.0
func get_poi_threat_tier(col: int, row: int) -> int    # Get 0–5
```

### Wave Control
```gdscript
func set_threat_escalation_enabled(enabled: bool) -> void
func clear_all_bandits() -> void
func force_spawn_wave_at(col: int, row: int, count: int) -> void
```

### Query
```gdscript
func get_highest_threat_poi() -> Vector2i
func get_pois_above_threat(min_threat: float) -> Array[Vector2i]
func is_woman_kidnapped() -> bool
func get_kidnapping_poi() -> Vector2i
```

---

## Invasion States

```gdscript
enum InvasionState { SAFE, THREATENED, INVADED, CONTESTED }
```

### State Transitions
```
Safe → Threatened (after 3 moves unvisited)
Threatened → Invaded (after 2 more moves, or 20% chance per move)
Invaded → Contested (player enters the tile)
Contested → Safe (player clears the invasion level)
Contested → Invaded (player dies or leaves)
```

---

## Configuration

### Timing
- Threat escalation: every overworld move (turn-based, not real-time)
- Turns to Threatened: 3 moves unvisited
- Turns to Invaded: 5 moves unvisited (or 20% random chance)

### Spawning
- Invasion level enemy density: 1.5× normal
- Invasion level width: 30 tiles (shorter than normal)
- Max simultaneous invaded tiles: 2

### Balance
- Recently liberated tiles: 5-move immunity
- Story-critical tiles: cannot be invaded during active quests
- Invasion XP bonus: 2× normal level

---

## Common Patterns

### Check threat before entering POI
```gdscript
var threat := get_poi_threat(col, row)
if threat >= 4.0:
    show_warning("DANGER: High threat level!")
```

### Display threat on UI
```gdscript
var desc := get_threat_description(threat)
var boss := get_boss_difficulty_name(tier)
threat_label.text = "%s - Boss: %s" % [desc, boss]
```

### Find most dangerous POI
```gdscript
var dangerous := get_highest_threat_poi()
var threat := get_poi_threat(dangerous.x, dangerous.y)
```

### Check for woman rescue quest
```gdscript
if is_woman_kidnapped():
    var location := get_kidnapping_poi()
    show_quest("Rescue woman at (%d, %d)" % [location.x, location.y])
```

---

## Signals

```gdscript
signal invasion_state_changed(pos: Vector2i, old_state: InvasionState, new_state: InvasionState)
signal zone_invaded(pos: Vector2i, faction: String)
signal zone_liberated(pos: Vector2i)
```

---

## Factions

| Faction | Zones | Enemies | Style |
|---------|-------|---------|-------|
| Street Dogs | 1 | Street Brutes, Razor Hounds | Fast, aggressive |
| The Syndicate | 2–3 | Riot Enforcers, Bone Soldiers | Slow, fortified |
| The Watchers | 3–4 | Floating Watchers, Smoke Mystics | Unpredictable, can skip Threatened |

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| No invasions happening | Check player has cleared Zone 2 (prerequisite) |
| Threat not escalating | Verify `_update_invasion_states()` called on each move |
| Too many invasions | Check max simultaneous cap (should be 2) |
| Tiles re-invading immediately | Check 5-move immunity after liberation |
| Faction mismatch | Verify `_assign_faction()` uses zone-based lookup |

---

## Data Structure

```gdscript
var invasion_data: Dictionary = {}    # Vector2i -> InvasionState
var turns_unvisited: Dictionary = {}  # Vector2i -> int
var invading_faction: Dictionary = {} # Vector2i -> String
```

---

## Performance Notes

- **48 screens** tracked (8×6 grid), POIs distributed across screens
- **Dictionary lookups** for all state queries (O(1))
- **Turn-based updates** — no per-frame cost
- State transitions only on player overworld movement

---

## See Also

- Full documentation: `docs/design/bandit-invasion-system.md`
- Enemy design: `docs/design/enemies.md`
- Overworld grid: `Scripts/overworld/overworld_grid.gd`
- Overworld map: `Scripts/overworld/overworld_map_generator.gd`
