# Setup & Quick Start

## 1. Project Structure

```
Game_Untitled_GoDot/
├── Assets/
│   └── Sprites/
│       ├── Characters/
│       ├── Enemies/
│       └── Enemies/Bosses/
├── Scripts/
│   ├── core/
│   ├── player/
│   ├── enemy/
│   ├── combat/
│   ├── level/
│   ├── ui/
│   ├── npc/
│   ├── camera/
│   └── overworld/
├── scenes/
│   ├── enemies/
│   ├── main_menu.tscn
│   ├── overworld.tscn
│   ├── level_street.tscn
│   ├── player_overworld.tscn
│   ├── player_side_scroller.tscn
│   └── projectile.tscn
├── audio/
│   ├── music/       (.ogg files)
│   └── sfx/         (.wav files)
└── project.godot
```

## 2. Autoload Singletons

Set up in **Project → Project Settings → Autoload**:

| Name | Script | Order |
|------|--------|-------|
| GameConfig | `Scripts/core/game_config.gd` | 1 |
| GameManager | `Scripts/core/game_manager.gd` | 2 |
| AudioManager | `Scripts/core/audio_manager.gd` | 3 |
| SaveManager | `Scripts/core/save_manager.gd` | 4 |

## 3. Collision Layers

Set up in **Project → Project Settings → Layer Names → 2D Physics**:

| Layer | Name | Used By |
|-------|------|---------|
| 1 | Player | Player CharacterBody2D |
| 2 | Enemy | All enemy scenes |
| 3 | Ground | Platforms, ground, walls |
| 4 | Ladder | Ladder Area2D (trigger) |
| 5 | Pickup | Item pickups (trigger) |
| 6 | Projectile | Bullets, enemy projectiles |

## 4. Scene Setup

### main_menu.tscn

```
MainMenu (Control) → main_menu.gd
└── VBoxContainer
    ├── NewGameButton (Button)
    ├── ContinueButton (Button)
    └── QuitButton (Button)
```

Set as main scene in **Project → Project Settings → Application → Run → Main Scene**.

### overworld.tscn

```
Overworld (Node2D) → overworld_scene.gd
└── PlayerOverworld (CharacterBody2D) → player_overworld.gd
    ├── Sprite2D
    ├── CollisionShape2D (RectangleShape2D: 10×14)
    ├── AnimationPlayer
    ├── PlayerStats → player_stats.gd
    └── Camera2D → camera_manager.gd (Mode: OVERWORLD, Zoom: 2×)
```

The `overworld_scene.gd` script manages screen-based navigation and generates content via `OverworldScreenGenerator`.

### level_street.tscn

```
LevelStreet (Node2D)
├── PlayerSideScroller (CharacterBody2D) → player_side_scroller.gd
│   ├── Sprite2D
│   ├── CollisionShape2D
│   ├── AnimationPlayer
│   ├── GroundCheck (RayCast2D)
│   ├── LadderCheck (Area2D)
│   ├── Hurtbox (Area2D)
│   ├── PlayerStats → player_stats.gd
│   └── PlayerCombat (Node2D) → player_combat.gd
│       ├── MeleeHitbox (Area2D)
│       └── FirePoint (Marker2D)
├── LevelGenerator (Node2D) → level_generator.gd
├── Camera2D → camera_manager.gd (Mode: SIDE_SCROLLER, Zoom: 3×)
├── HUD (CanvasLayer) → hud.gd
│   └── MarginContainer/VBoxContainer
│       ├── HealthLabel
│       ├── AmmoLabel
│       ├── XPLabel
│       ├── CashLabel
│       └── WaveLabel
└── DefeatScreen (CanvasLayer) → defeat_screen.gd
    └── CenterContainer/VBoxContainer
        ├── RetryButton
        └── MenuButton
```

The `LevelGenerator` procedurally creates the level at runtime (ground, platforms, ladders, enemies, pickups, exit).

### player_side_scroller.tscn (reusable scene)

```
PlayerSideScroller (CharacterBody2D) → player_side_scroller.gd
├── Sprite2D (32×32 character sprite)
├── CollisionShape2D (RectangleShape2D)
├── AnimationPlayer
├── GroundCheck (RayCast2D, target: 0, 12)
├── LadderCheck (Area2D, mask: Layer 4)
├── Hurtbox (Area2D, mask: Layer 2)
├── PlayerStats → player_stats.gd
└── PlayerCombat (Node2D) → player_combat.gd
    ├── MeleeHitbox (Area2D)
    └── FirePoint (Marker2D, position: 8, 0)
```

## 5. Controls

| Input | Action |
|-------|--------|
| WASD / Arrows | Move |
| Space | Jump |
| X | Melee attack |
| Z | Ranged attack (uses ammo) |
| V | Sonic Cry (voice, 15s cooldown) |
| B | Operatic Scream (voice, 8s cooldown) |
| Ctrl | Crouch |
| S / Down | Backdash (side-scroller) |
| E / Enter | Interact / Enter POI / Exit level |
| ESC | Pause menu |
| Up/Down | Climb ladder |

## 6. Testing Checklist

- [ ] MainMenu → "New Game" loads Overworld
- [ ] Player spawns and moves (WASD) on overworld
- [ ] Overworld map generates (roads, buildings, POIs visible)
- [ ] POI entry loads level_street scene
- [ ] Ground is solid (player doesn't fall through)
- [ ] Melee attack hits enemies (X)
- [ ] Ranged attack fires projectile and uses ammo (Z)
- [ ] Voice attacks work (V, B) with cooldowns
- [ ] Ladder climbing works (Up/Down near ladder)
- [ ] Enemies take damage, die, award XP/cash
- [ ] Pickups auto-collect, HUD updates
- [ ] All waves cleared → level exit becomes active
- [ ] Level exit returns to Overworld
- [ ] Defeat screen shows on death, retry reloads scene
- [ ] Pause menu works (ESC)
- [ ] Save/Load persists stats across sessions
- [ ] No errors in Output panel

## 7. Common Issues & Fixes

| Problem | Fix |
|---------|-----|
| Player falls through ground | Ground StaticBody2D needs CollisionShape2D; check collision layers |
| Enemies don't spawn | LevelGenerator needs valid `level_type` and `difficulty` exports |
| Can't climb ladder | Ladder must be Area2D on Layer 4; player needs LadderCheck area |
| Camera won't follow | CameraManager needs `target` assigned (done in scene scripts) |
| HUD not updating | HUD script reads `GameManager.player_stats` — ensure PlayerStats exists |
| Sprites invisible | Check Sprite2D has texture assigned or procedural generation runs |
| Scene won't load | Verify scene path matches `GameConfig.SCENE_*` constants |
| Combat doesn't connect | Enemies must be in "enemies" group; check `_get_enemies_in_range()` |
| Pickups don't collect | Pickup Area2D needs `body_entered` signal connected |
| No audio | Check audio bus names ("Music", "SFX") exist in Audio Bus Layout |
| Autoload not found | Verify all 4 singletons are registered in Project Settings → Autoload |

## 8. GameConfig Tuning Reference

Edit `Scripts/core/game_config.gd` to adjust difficulty:

| Constant | Default | Effect |
|----------|---------|--------|
| `PLAYER_MOVE_SPEED` | 72.0 | Player horizontal speed (px/s) |
| `PLAYER_JUMP_FORCE` | 200.0 | Jump height |
| `PLAYER_INVINCIBILITY` | 0.8s | I-frames after hit |
| `GRAVITY` | 480.0 | Gravity strength |
| `MELEE_DAMAGE` | 1 | Punch damage |
| `RANGED_DAMAGE` | 2 | Bullet damage |
| `SONIC_CRY_DAMAGE` | 3 | Voice attack damage |
| `SONIC_CRY_COOLDOWN` | 15.0s | Voice attack cooldown |
| `OPERATIC_SCREAM_DAMAGE` | 1 | Scream damage |
| `OPERATIC_SCREAM_STUN` | 0.5s | Stun duration |
| `OPERATIC_SCREAM_COOLDOWN` | 8.0s | Scream cooldown |
| `ENEMY_DETECTION_RANGE` | 140.0 | How far enemies spot you (px) |
| `ENEMY_ATTACK_RANGE` | 24.0 | How close to trigger attack (px) |
| `INITIAL_MAX_LIFE` | 10 | Starting HP |
| `INITIAL_MAX_AMMO` | 20 | Starting ammo |
| `XP_LEVEL_SCALING` | 1.1× | XP requirement growth per level |
| `HEALTH_POTION_AMOUNT` | 5 | HP restored per potion |
| `AMMO_BOX_AMOUNT` | 10 | Ammo restored per box |
| `PICKUP_PULL_RADIUS` | 96.0 | Auto-collect magnet range (px) |
| `OVERWORLD_PLAYER_SPEED` | 64.0 | Overworld movement speed (px/s) |

**Easier game**: Increase `INITIAL_MAX_LIFE`, decrease `ENEMY_DETECTION_RANGE`, increase `PLAYER_INVINCIBILITY`.
**Harder game**: Decrease `MELEE_DAMAGE`, increase `XP_LEVEL_SCALING`, decrease `HEALTH_POTION_AMOUNT`.

## 9. Adding New Content

### New Enemy
1. Create `Scripts/enemy/my_enemy.gd` extending `EnemyBase`
2. Override `_ai_behavior(delta)` for custom AI
3. Set exports: `health`, `damage`, `xp_reward`, `cash_reward`, `move_speed`
4. Create scene in `scenes/enemies/my_enemy.tscn` with CharacterBody2D root
5. Add `Sprite2D`, `CollisionShape2D`, `AnimationPlayer` children
6. Add XP/cash constants to `game_config.gd`

### New Scene/Level Type
1. Add scene path constant to `game_config.gd`
2. Add `LevelType` enum value in `level.gd`
3. Add ground color in `level_generator.gd` → `_get_ground_color()`
4. Create the `.tscn` file with LevelGenerator node

### New Audio
- Music: Save as `.ogg` in `audio/music/` — play with `AudioManager.play_music("filename")`
- SFX: Save as `.wav` in `audio/sfx/` — play with `AudioManager.play_sfx("filename")`
