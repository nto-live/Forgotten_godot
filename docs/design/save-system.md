# Save System

## Overview

Protection Racket uses a JSON-based save file managed by the `SaveManager` autoload. The game autosaves at key moments and supports a single save slot. Save data persists all player progress, quest state, and world state.

---

## Save File Location

Godot's `user://` path resolves to:

| Platform | Path |
|----------|------|
| Windows | `%APPDATA%\Godot\app_userdata\Protection Racket\savegame.json` |
| macOS | `~/Library/Application Support/Godot/app_userdata/Protection Racket/savegame.json` |
| Linux | `~/.local/share/godot/app_userdata/Protection Racket/savegame.json` |

The constant in code: `const SAVE_PATH := "user://savegame.json"`

---

## Save File Schema

```json
{
  "version": 1,
  "timestamp": "2026-05-23T14:30:00",

  "player": {
    "level": 1,
    "xp": 0,
    "xp_to_next_level": 100,
    "life": 10,
    "max_life": 10,
    "ammo": 20,
    "max_ammo": 20,
    "cash": 0,
    "inventory": [],
    "has_flour_bag": false,
    "equipped_weapon": "brass_knuckles",
    "has_machine_gun": false,
    "machine_gun_ammo": 0
  },

  "overworld": {
    "player_position": { "x": 0, "y": 0 },
    "player_grid_cell": { "col": 0, "row": 0 },
    "cleared_pois": [],
    "poi_threat_levels": {
      "0_1": 0.0,
      "0_3": 0.0,
      "0_5": 1.2
    }
  },

  "quests": {
    "cake_quest": "not_started",
    "dog_adopted": false,
    "sabbatical_triggered": false,
    "sabbatical_complete": false,
    "woman_kidnapped": false,
    "woman_dead": false
  },

  "relationships": {
    "woman": 0,
    "pawn_shop_owner": 0,
    "nightclub_singer": 0,
    "dock_foreman": 0,
    "cathedral_priest": 0
  },

  "sabbatical": {
    "rare_items_found": [],
    "npc_milestones": [],
    "piano_interaction": false
  },

  "dog": {
    "adopted": false,
    "phase": "none",
    "pois_cleared_since_adopt": 0
  },

  "stats_tracking": {
    "enemies_killed": 0,
    "bosses_defeated": 0,
    "deaths": 0,
    "playtime_seconds": 0,
    "pois_cleared_total": 0
  }
}
```

---

## Field Descriptions

### player

| Field | Type | Description |
|-------|------|-------------|
| `level` | int | Current player level (starts at 1) |
| `xp` | int | Current XP toward next level |
| `xp_to_next_level` | int | XP threshold for next level-up |
| `life` | int | Current HP |
| `max_life` | int | Maximum HP (increases on level-up) |
| `ammo` | int | Current ammo count |
| `max_ammo` | int | Maximum ammo (increases on level-up) |
| `cash` | int | Total cash held |
| `inventory` | Array[String] | Item IDs currently held |
| `has_flour_bag` | bool | Whether player has a flour bag (cake quest) |
| `equipped_weapon` | String | Current melee weapon ID |
| `has_machine_gun` | bool | Whether machine gun is unlocked (post-sabbatical) |
| `machine_gun_ammo` | int | Separate ammo pool for machine gun |

### overworld

| Field | Type | Description |
|-------|------|-------------|
| `player_position` | {x, y} | World position on overworld map |
| `player_grid_cell` | {col, row} | Current grid cell (0-indexed) |
| `cleared_pois` | Array[String] | POI IDs that have been cleared (format: "col_row") |
| `poi_threat_levels` | Dict | Current threat level per POI (format: "col_row": float) |

### quests

| Field | Type | Description |
|-------|------|-------------|
| `cake_quest` | String | "not_started", "active", or "complete" |
| `dog_adopted` | bool | Whether the dog has been found and adopted |
| `sabbatical_triggered` | bool | Whether sabbatical sequence has been initiated |
| `sabbatical_complete` | bool | Whether Charlie has returned from sabbatical |
| `woman_kidnapped` | bool | Whether the Woman NPC is currently kidnapped |
| `woman_dead` | bool | Permanent game-over flag — if true, game ends on load |

### relationships

Key-value pairs mapping NPC IDs to integer relationship values. See dialogue-system.md for tier definitions.

### sabbatical

| Field | Type | Description |
|-------|------|-------------|
| `rare_items_found` | Array[String] | IDs of rare hidden items collected (need 5) |
| `npc_milestones` | Array[String] | NPC milestone IDs achieved (need 5) |
| `piano_interaction` | bool | Whether the hidden piano in the cathedral has been found |

### dog

| Field | Type | Description |
|-------|------|-------------|
| `adopted` | bool | Whether dog has been adopted |
| `phase` | String | "none", "puppy", "adult", or "monster" |
| `pois_cleared_since_adopt` | int | POIs cleared since adoption (adult at 5+) |

### stats_tracking

Optional statistics for leaderboard and ending determination. Not required for gameplay but used for the combat-path ending and score display.

---

## Autosave Triggers

The game autosaves at these moments:

| Trigger | When |
|---------|------|
| Level cleared | Player exits a side-scrolling stage after defeating all waves |
| Boss defeated | Immediately after boss HP reaches 0 |
| Level up | After XP threshold is crossed and stats are updated |
| Quest completed | After quest rewards are applied |
| Major item acquired | After a key/rare item enters inventory |
| Overworld transition | When entering or exiting a POI |

---

## Save/Load Flow

### Saving

```gdscript
# SaveManager.save_game() flow:
# 1. Gather current state from GameManager.player_stats
# 2. Gather overworld state (position, threats, cleared POIs)
# 3. Gather quest/relationship state
# 4. Serialize to JSON dictionary
# 5. Write to user://savegame.json via FileAccess
```

### Loading

```gdscript
# SaveManager.load_game() flow:
# 1. Check if user://savegame.json exists
# 2. Read and parse JSON
# 3. Validate version field for migration
# 4. Apply player stats
# 5. Apply overworld state
# 6. Apply quest/relationship state
# 7. Check woman_dead flag — if true, trigger game over
```

### New Game

```gdscript
# SaveManager.delete_save() flow:
# 1. Delete user://savegame.json if it exists
# 2. GameManager resets all state to defaults
# 3. Player spawns at Central Park (R0, C0)
```

---

## Version Migration

The `version` field in the save file allows for forward-compatible changes:

```gdscript
func _migrate_save(data: Dictionary) -> Dictionary:
    var version := data.get("version", 0)
    
    if version < 1:
        # Add fields introduced in v1
        data["relationships"] = {}
        data["sabbatical"] = {"rare_items_found": [], "npc_milestones": [], "piano_interaction": false}
        data["version"] = 1
    
    # Future migrations go here
    return data
```

When adding new save fields:
1. Increment the version number
2. Add a migration step that provides defaults for the new fields
3. Existing saves load cleanly with the new defaults applied

---

## Error Handling

| Scenario | Behavior |
|----------|----------|
| Save file missing | Start fresh (new game state) |
| Save file corrupted (invalid JSON) | Log error, start fresh |
| Save file has unknown fields | Ignore unknown fields, load known ones |
| Save file missing expected fields | Use defaults from GameConfig |
| Write failure (disk full, permissions) | Log error, notify player via HUD message |

---

## Current Implementation vs. Full Schema

The current `save_manager.gd` saves a subset of the full schema (player stats only). The following fields need to be added to reach full coverage:

| Category | Status |
|----------|--------|
| Player stats (level, xp, life, ammo, cash, inventory) | ✅ Implemented |
| Overworld position and grid cell | ❌ Not yet saved |
| Cleared POIs list | ❌ Not yet saved |
| POI threat levels | ❌ Not yet saved |
| Quest state | ❌ Not yet saved |
| Relationship values | ❌ Not yet saved |
| Sabbatical progress | ❌ Not yet saved |
| Dog companion state | ❌ Not yet saved |
| Stats tracking | ❌ Not yet saved |
| Version field and migration | ❌ Not yet saved |
