# Script Reference

## File Tree

```
Scripts/
├── core/
│   ├── audio_manager.gd
│   ├── charlie_sabbatical.gd
│   ├── game_config.gd
│   ├── game_manager.gd
│   ├── player_stats.gd
│   └── save_manager.gd
├── player/
│   ├── dog_companion.gd
│   ├── player_combat.gd
│   ├── player_overworld.gd
│   └── player_side_scroller.gd
├── enemy/
│   ├── bone_soldier.gd
│   ├── boss_enemy.gd
│   ├── enemy_base.gd
│   ├── floating_watcher.gd
│   ├── razor_hound.gd
│   ├── riot_enforcer.gd
│   ├── sewer_crawler.gd
│   ├── smoke_mystic.gd
│   └── street_brute.gd
├── combat/
│   └── projectile.gd
├── level/
│   ├── level.gd
│   └── level_generator.gd
├── ui/
│   ├── defeat_screen.gd
│   ├── hud.gd
│   └── main_menu.gd
├── npc/
│   ├── npc_base.gd
│   └── woman_npc.gd
├── camera/
│   └── camera_manager.gd
└── overworld/
    ├── overworld_grid.gd
    ├── overworld_patrol.gd
    ├── overworld_scene.gd
    └── overworld_screen_generator.gd
```

---

## Core

**game_manager.gd** — Central hub coordinating all game systems. Autoload singleton.
`pause_game()` · `resume_game()` · `toggle_pause()` · `change_scene(path)` · `save_progress()` · `quit_game()`
Signals: `scene_changed(scene_name)` · `game_paused(paused)`

**player_stats.gd** (`class_name PlayerStats`) — RPG progression and stat management.
`take_damage(int)` · `heal(int)` · `add_xp(int)` · `add_cash(int)` · `use_ammo(int)` · `restore_ammo(int)` · `has_ammo()` · `add_item(String)` · `remove_item(String)` · `has_item(String)` · `reset_stats()`
Signals: `stats_changed` · `player_died` · `level_up(new_level)`

**save_manager.gd** — JSON save/load to `user://savegame.json`. Autoload singleton.
`save_game()` · `load_game()` · `delete_save()`

**audio_manager.gd** — Music and SFX playback. Autoload singleton.
`play_music(track_name)` · `stop_music()` · `play_sfx(sfx_name)`
Audio paths: `res://audio/music/<name>.ogg` · `res://audio/sfx/<name>.wav`

**game_config.gd** — Centralized tuning constants (speeds, damage, ranges, scene paths). Autoload singleton.

**charlie_sabbatical.gd** (`class_name CharlieSabbatical`) — Hidden sabbatical mechanic manager.
`register_npc_interaction(name)` · `set_dog_companion(bool)` · `activate_hidden_trigger(name)` · `increment_pois_cleared()` · `get_damage_bonus()` · `get_speed_multiplier()` · `is_sabbatical_completed()` · `is_machine_gun_unlocked()` · `refill_machine_gun_ammo(int)`
Signals: `sabbatical_triggered` · `sabbatical_completed`

---

## Player

**player_side_scroller.gd** (`class_name PlayerSideScroller`) — Zelda II-style side-scrolling movement and physics.
`apply_hit(damage, knockback_dir)` · `set_attacking(bool)` · `set_speed_multiplier(float)`
Signals: `hit_taken(damage)` · `died`
Children: `Sprite2D`, `AnimationPlayer`, `GroundCheck`, `LadderCheck`, `PlayerStats`, `PlayerCombat`, `Hurtbox`

**player_combat.gd** (`class_name PlayerCombat`) — Attack execution (melee, ranged, voice).
`attack_melee()` · `attack_ranged()` · `attack_voice_sonic_cry()` · `attack_voice_operatic_scream()`
Children: `MeleeHitbox` (Area2D), `FirePoint` (Marker2D)

**player_overworld.gd** (`class_name PlayerOverworld`) — Top-down 8-direction overworld movement.
Children: `Sprite2D`, `AnimationPlayer`, `PlayerStats`

**dog_companion.gd** (`class_name DogCompanion`) — Dog companion with 3 phases (Puppy → Adult → Monster).
`adopt_dog()` · `on_poi_cleared()` · `upgrade_to_adult()` · `upgrade_to_monster()` · `take_damage(int)`
Signals: `phase_changed(new_phase)`
Phases: `PUPPY` (cosmetic), `ADULT` (bark stun), `MONSTER` (autonomous combat, 3 dmg, 50 HP)

---

## Enemy

**enemy_base.gd** (`class_name EnemyBase`) — Base class for all enemies.
`take_damage(damage, knockback)` · `die()` · `set_stunned(duration)`
Signals: `defeated(xp_reward, cash_reward)`
Exports: `health`, `damage`, `xp_reward`, `cash_reward`, `move_speed`, `detection_range`, `attack_range`, `attack_cooldown`

**street_brute.gd** — Slow melee patrol enemy. 10 XP, 5 cash.

**riot_enforcer.gd** — Shielded blocker. 15 XP, 8 cash.

**razor_hound.gd** — Ranged, throws returning blades. 12 XP, 6 cash.

**bone_soldier.gd** — Aggressive jumper, high damage. 14 XP, 7 cash.

**smoke_mystic.gd** — Teleporting ranged attacker. 13 XP, 9 cash.

**sewer_crawler.gd** — Low-profile crawler. 11 XP, 5 cash.

**floating_watcher.gd** — Flying sine-wave enemy, fires slow projectiles. 13 XP, 6 cash.

**boss_enemy.gd** (`class_name BossEnemy`) — Multi-phase boss with escalating behavior.
`take_damage(damage, knockback)` — triggers phase transitions based on HP thresholds.
Signals: `phase_changed(new_phase)`
Exports: `boss_name`, `total_phases`, `phase_health` (Array[int])

---

## Combat

**projectile.gd** (`class_name Projectile`) — Directional projectile that damages enemies on contact.
`setup(direction, speed, damage)` — 3s lifetime, destroys on enemy/wall hit.

---

## Level

**level.gd** (`class_name LevelController`) — Level state and wave-based encounter management.
`initialize_waves(wave_data)` · `start_waves()` · `register_enemy_defeated()` · `get_current_wave()` · `get_total_waves()`
Signals: `wave_started(wave_index)` · `wave_cleared(wave_index)` · `level_cleared`
Enums: `LevelType { STREET, CATHEDRAL, SEWER }` · `LevelDifficulty { EASY, MEDIUM, HARD, VERY_HARD }`

**level_generator.gd** (`class_name LevelGenerator`) — Procedural level layout generation.
Creates: ground, platforms, ladders, pickups, exit, and enemy waves at runtime.
Exports: `level_type`, `difficulty`, `seed_value`

---

## UI

**main_menu.gd** — Title screen. New Game / Continue / Quit.

**hud.gd** — In-game HUD showing HP, Ammo, XP/Level, Cash, Wave info.

**defeat_screen.gd** — Game over screen. Retry (reload scene) or return to main menu.

---

## NPC

**npc_base.gd** (`class_name NPCBase`) — Base NPC with interaction and dialogue support.
`start_interaction()` · `end_interaction()`
Signals: `interaction_started` · `interaction_ended`
Exports: `npc_name`, `dialogue_lines`, `interaction_range`

**woman_npc.gd** (`class_name WomanNPC`) — Heals player (+5 HP, +50 XP). Cake quest: +200 XP.
Tracks heal count and cake quest state. Reports to sabbatical system.

---

## Camera

**camera_manager.gd** (`class_name CameraManager`) — Camera mode switching and target following.
`set_mode(mode, follow_target)`
Enum: `CameraMode { OVERWORLD, SIDE_SCROLLER }`
Exports: `smoothing_speed`, `overworld_zoom`, `sidescroller_zoom`

---

## Overworld

**overworld_scene.gd** — Overworld scene root. Manages screen-based navigation (Zelda II style). Handles screen transitions, loading/unloading screen content, and POI spawning.
Signals: `screen_changed(new_col, new_row)`

**overworld_grid.gd** (`class_name OverworldGrid`) — Grid data structure (8×6 screens, 2560×480px each).
`get_screen_type(col, row)` · `set_screen_type(col, row, type)` · `is_valid_screen(col, row)` · `is_screen_locked(col, row)` · `lock_screen(col, row)` · `unlock_screen(col, row)` · `add_poi(col, row, data)` · `get_pois(col, row)` · `world_to_screen(world_pos)` · `screen_to_world(col, row)`
Enum: `ScreenType { RESIDENTIAL, COMMERCIAL, INDUSTRIAL, PARK, WATER, DOCK, CATHEDRAL, SEWER_DISTRICT }`

**overworld_screen_generator.gd** (`class_name OverworldScreenGenerator`) — Generates visual content for a single overworld screen. Creates roads, buildings, parks, decorations, POIs, and collision for one 2560×480 screen.

**overworld_patrol.gd** (`class_name OverworldPatrol`) — Patrol enemy on the overworld. Triggers combat encounter on contact.
Exports: `patrol_speed`, `patrol_distance`

---

## Quick Navigation

| Need to...                | Go to                          |
|---------------------------|--------------------------------|
| Edit player movement      | `player_side_scroller.gd`      |
| Edit overworld movement   | `player_overworld.gd`          |
| Add a new enemy           | Inherit from `enemy_base.gd`   |
| Change combat mechanics   | `player_combat.gd`             |
| Adjust balance/tuning     | `game_config.gd`               |
| Modify UI/HUD             | `hud.gd`                       |
| Change level generation   | `level_generator.gd`           |
| Add sounds                | `audio_manager.gd`             |
| Edit save system          | `save_manager.gd`              |
| Edit camera behavior      | `camera_manager.gd`            |
| Add NPC dialogue          | `npc_base.gd`                  |
| Edit overworld map        | `overworld_screen_generator.gd`|
| Dog companion behavior    | `dog_companion.gd`             |
| Sabbatical mechanic       | `charlie_sabbatical.gd`        |
| Boss enemy behavior       | `boss_enemy.gd`                |

## Autoload Singletons

```gdscript
GameManager    # game_manager.gd
AudioManager   # audio_manager.gd
SaveManager    # save_manager.gd
GameConfig     # game_config.gd
```

## Scenes

```
scenes/
├── main_menu.tscn
├── overworld.tscn
├── level_street.tscn
├── player_overworld.tscn
├── player_side_scroller.tscn
├── projectile.tscn
└── enemies/
    └── street_brute.tscn
```
