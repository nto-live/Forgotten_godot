# Controls

## Overworld (Top-Down)

| Input | Keyboard | Xbox 360 Controller |
|-------|----------|---------------------|
| Move Charlie (8-directional) | WASD / Arrow Keys | Left Stick / D-Pad |
| Interact with NPC / Enter POI | E | A Button |
| Open Inventory | I | Back Button |
| Pause Menu | ESC | Start Button |

## Side-Scroller (Combat)

| Input | Keyboard | Xbox 360 Controller |
|-------|----------|---------------------|
| Move left/right | A / D / Arrow Keys | Left Stick / D-Pad |
| Jump | Space | A Button |
| Crouch (0.3× speed, lower hitbox) | Ctrl | B Button |
| Backdash (quick retreat, brief i-frames) | S / Down Arrow | Left Trigger (LT) |
| Melee Attack (1 dmg, short range) | X | X Button |
| Ranged Attack (2 dmg, uses ammo) | Z | Y Button |
| Sonic Cry — 3 dmg, heavy knockback, 15s CD | V | Left Bumper (LB) |
| Operatic Scream — 1 dmg, stuns 0.5s, 8s CD | B | Right Bumper (RB) |
| Climb ladder (when touching) | Up / Down | Left Stick Up/Down / D-Pad |
| Exit Level (at exit point) | E / Return | A Button |
| Flee (abandon mission) | Q | Right Stick Click (RS) |
| Pause Menu | ESC | Start Button |

## Xbox 360 Controller Layout

```
         [LB]                    [RB]
         [LT]                    [RT]
    ┌─────────────────────────────────────┐
    │  [Back]                  [Start]    │
    │       ┌───┐        [Y]             │
    │       │LS │      [X] [B]           │
    │       └───┘        [A]             │
    │                                     │
    │   [D-Pad]              ┌───┐       │
    │                        │RS │       │
    │                        └───┘       │
    └─────────────────────────────────────┘
```

### Button Mapping Summary

| Xbox 360 Button | Game Action |
|-----------------|-------------|
| Left Stick / D-Pad | Movement (analog supported) |
| A | Jump / Interact / Confirm |
| B | Crouch / Cancel |
| X | Melee Attack |
| Y | Ranged Attack |
| LB (Left Bumper) | Sonic Cry |
| RB (Right Bumper) | Operatic Scream |
| LT (Left Trigger) | Backdash |
| Start | Pause |
| Back | Inventory |
| RS (Right Stick Click) | Flee Mission |

### Analog Movement

The left analog stick provides smooth analog movement with a 0.2 deadzone. Tilting the stick partially results in proportional movement speed in the overworld. The D-Pad provides digital (full-speed) directional input as an alternative.

### Rumble Feedback

The controller vibrates to provide tactile feedback during:

| Event | Intensity | Duration |
|-------|-----------|----------|
| Melee attack lands | Light (weak motor) | 0.1s |
| Ranged attack fired | Light (weak motor) | 0.08s |
| Sonic Cry | Strong (both motors) | 0.2s |
| Operatic Scream | Medium (weak motor) | 0.15s |
| Taking damage | Strong (strong motor) | 0.25s |
| Backdash | Light (weak motor) | 0.1s |

## Input Actions (Godot Project Settings)

| Action Name | Keyboard | Controller |
|-------------|----------|------------|
| `move_left` | A, Left Arrow | Left Stick Left, D-Pad Left |
| `move_right` | D, Right Arrow | Left Stick Right, D-Pad Right |
| `move_up` | W, Up Arrow | Left Stick Up, D-Pad Up |
| `move_down` | S, Down Arrow | Left Stick Down, D-Pad Down |
| `jump` | Space | A (button 0) |
| `crouch` | Ctrl | B (button 1) |
| `backdash` | S, Down Arrow | LT (axis 4) |
| `attack_melee` | X | X (button 2) |
| `attack_ranged` | Z | Y (button 3) |
| `voice_sonic_cry` | V | LB (button 9) |
| `voice_operatic_scream` | B | RB (button 10) |
| `interact` | E | A (button 0) |
| `pause` | Escape | Start (button 6) |
| `inventory` | I | Back (button 4) |
| `flee` | Q | RS Click (button 5) |

## Notes

- The controller is detected automatically via XInput. Plug in and play — no configuration needed.
- Keyboard and controller can be used simultaneously; the game responds to whichever input is active.
- All controller bindings use `device: -1` so any connected controller works.
- Deadzone for movement axes is set to 0.2 for responsive analog control without drift.
