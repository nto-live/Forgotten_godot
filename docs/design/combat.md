# Combat System

## Road Bandit Encounters

When Charlie encounters a bandit patrol on the overworld road, he can stop them and initiate a one-screen battle. This is a quick, self-contained fight that takes place on a single screen — no scrolling, no waves. Just Charlie vs. the bandit(s) in a compact arena.

### Trigger

- Charlie walks into a bandit patrol's collision area on the overworld
- A prompt appears: "Press E to fight"
- If Charlie presses E, the game transitions to a bandit encounter scene
- If Charlie walks away, nothing happens (bandits don't force encounters)

### Encounter Design

- **Single screen**: The battle arena is exactly one native screen (320×240 pixels)
- **No waves**: All enemies spawn at once — typically 1–3 bandits depending on the overworld threat level
- **No exit gate**: The encounter ends immediately when all enemies are defeated
- **Quick fights**: Designed to last 10–30 seconds, not full levels

### Arena Layout

- Flat ground with 1–2 small elevated platforms for tactical positioning
- Left/right walls to prevent running away
- Simple street-themed background (alley, dead-end road)

### Rewards

Winning a road bandit encounter grants:

| Reward | Amount | Notes |
|--------|--------|-------|
| Health | +3 HP | Immediate heal (capped at max) |
| Gun Ammo | +5 ammo | Immediate restore (capped at max) |
| XP | 15–30 | Scales with number of bandits |
| Cash | 5–15 | Scales with number of bandits |

### Enemy Composition

Enemies are drawn from the Street enemy pool, scaled by the screen's threat level:

| Threat Level | Enemies |
|--------------|---------|
| 1 (Light gray) | 1 Street Brute |
| 2 (Yellow) | 1 Street Brute + 1 Razor Hound |
| 3 (Orange) | 2 Street Brutes + 1 Riot Enforcer |
| 4+ (Red) | 2 Riot Enforcers + 1 Razor Hound |

### Design Intent

- Provides a quick combat fix between POI runs
- Rewards players for engaging with overworld threats directly
- Health and ammo rewards encourage proactive bandit clearing
- Keeps the overworld feeling dangerous and interactive
- Reduces bandit threat on the current screen slightly (−0.5 threat on clear)

---

## Movement Philosophy

Charlie moves with deliberate, weighty action-platforming physics. Combat is grounded and tactical — committed positioning matters, precise platforming is required, and strategic play is rewarded over speed.

### Movement Feel

- Grounded and tactical
- Committed positioning matters
- Precise platforming required
- Deliberate heavy build
- Readable silhouette
- Not floaty
- Vertical emphasis (up/down navigation)

### Movement States

- Idle
- Walk left/right
- Jump
- Fall
- Climb (ladders/ropes)
- Crouch
- Backdash
- Attack standing
- Attack crouching
- Attack airborne
- Attack on ladder
- Shoot
- Hurt
- Death
- Recovering from knockback

### Movement Rules

- Left/right movement with acceleration and deceleration
- Jump has fixed initial force with moderate air control
- Crouch prevents horizontal movement, enables ducking under attacks
- Attack briefly locks movement or slows momentum
- Taking damage causes knockback and brief stun
- Landing has a 2-frame recovery window
- Ladder climbing for vertical navigation between platforms
- Pushing/pulling mechanic — can push against walls to climb certain surfaces
- Positional combat — enemies respect elevation, attacks have limited vertical range

---

## Melee Combat

Charlie uses close-range mobster weapons: brass knuckles, blackjack, cane strike, reinforced glove.

### Attack Positions

| Position | Hitbox | Notes |
|----------|--------|-------|
| **Standing strike** | Forward, waist-to-head height | Does NOT hit crawling enemies |
| **Crouching strike** | Lower, ankle-to-waist | Hits crawling/low enemies only |
| **Aerial strike** | Down + Attack in air, hits below Charlie | Useful for elevated threats; high-risk (vulnerable in air) |

### Weapon Stats

| Weapon | Speed | Range |
|--------|-------|-------|
| Brass knuckles | Quick | 1 unit |
| Blackjack | Medium | 1.5 units |
| Cane | Slow | 2 units |

### Positioning Mechanics

- Enemies can be pushed back to platform edges
- Knockback strength depends on attack power and enemy position
- Some enemies cannot be moved (shielded)

---

## Ranged Combat

Charlie can use firearms. Ranged attacks consume AMMO which is limited and precious.

| Weapon | Fire Mode | Ammo Use | Notes |
|--------|-----------|----------|-------|
| Pistol | Single shots | Low | Standard ranged option |
| Machine pistol | Rapid fire | High (burns ammo quickly) | Burst damage |
| Rocket launcher | Powerful, slow | Very limited | Reserved for tough targets |

### Aiming Directions

- **Horizontal (default):** Projectiles fire left or right based on facing direction.
- **Upward:** Hold UP while pressing the shoot button to fire straight up. Useful for hitting enemies on platforms above or airborne threats.
- **Downward:** Hold DOWN while pressing the shoot button to fire straight down. Useful while jumping or on platforms to hit enemies below.

Projectiles travel in the aimed direction and pass through obstacles. Tactical use: reserve for tougher enemies or boss phases.

---

## Voice-Based Combat (Magic Equivalent)

Charlie's operatic training replaces traditional magic. Voice attacks have cooldowns and tactical purposes. Cannot use while attacking or recovering.

### V — Sonic Cry (Primary Voice Attack)

| Stat | Value |
|------|-------|
| Range | 3 units (affects entire platform or cross platforms) |
| Damage | 3 |
| Knockback | Heavy — pushes enemies away powerfully |
| Cooldown | 15 seconds |
| Effect | Area damage and displacement |
| Tactical Use | Clear space, push enemies off platforms, create breathing room |

### B — Operatic Scream (Support Voice Attack)

| Stat | Value |
|------|-------|
| Range | 2 units (close radius) |
| Damage | 1 (minimal) |
| Cooldown | 8 seconds |
| Effect | Stuns enemies for 0.5 seconds, disrupts attacks in progress |
| Tactical Use | Crowd control, interrupt dangerous enemy abilities |

---

## Control Scheme

The game supports both keyboard and Xbox 360-type controllers (XInput). Controller input is the recommended experience — the analog stick provides smooth directional movement and the button layout maps naturally to Charlie's combat actions. All gameplay is fully playable with either input method; the game detects the active device and displays matching button prompts automatically.

### Overworld Controls (Top-Down)

| Action | Keyboard | Xbox 360 Controller |
|--------|----------|---------------------|
| Move Charlie | WASD / Arrow Keys | Left Stick |
| Interact / Enter POI | E | A Button |
| Open Inventory | I | Back Button |
| Pause Menu | ESC | Start Button |

### Side-Scroller Controls (Combat)

| Action | Keyboard | Xbox 360 Controller |
|--------|----------|---------------------|
| Move left/right | A / D / Arrow Keys | Left Stick / D-Pad |
| Jump | Space | A Button |
| Crouch | Ctrl | Left Stick Down (hold) |
| Backdash | S / Down Arrow | B Button |
| Melee Attack | X | X Button |
| Ranged Attack | Z | Right Trigger |
| Voice — Sonic Cry | V | Left Bumper |
| Voice — Operatic Scream | B key | Right Bumper |
| Exit Level (at exit point) | E / Return | Y Button |
| Open Inventory | I | Back Button |
| Pause Menu | ESC | Start Button |

### Controller Notes

- **Analog movement**: Left stick provides full analog directional input in the overworld. In side-scroller mode, horizontal input uses a dead zone threshold — slight tilt = walk, full tilt = run.
- **Rumble feedback**: Controller vibration triggers on heavy hits received, Sonic Cry activation, boss phase transitions, and knockback events. Intensity scales with damage.
- **D-Pad shortcuts**: D-Pad Up/Down cycles through equipped weapons in combat. D-Pad Left/Right is unused (reserved for future item quick-select).
- **Trigger zones**: Right Trigger uses analog pressure — light press = single shot, full press = sustained fire (machine pistol only).
- **Compatibility**: Supports Xbox 360, Xbox One, Xbox Series controllers natively via XInput. PlayStation controllers work through Steam Input or DS4Windows mapping. Generic DirectInput controllers require manual binding in the options menu.

---

## Defensive Options

### Backdash

- Quick backward hop in the direction opposite Charlie's facing
- Provides brief invincibility frames (4 frames / ~0.13s) at the start of the dash
- Covers approximately 2 tiles of distance
- Cannot attack during the backdash animation
- 0.6 second cooldown between backdashes
- Usable on the ground only (not in air or while climbing)
- Primary defensive tool for creating space after an attack or dodging incoming hits
- Can be cancelled into from melee attack recovery (allows hit-and-run tactics)

### Crouching

- Reduces damage taken
- Enables low attacks
- Cannot move while crouching (deliberate commitment)
- Vulnerable to high attacks

### Block (Stance)

- Charlie can reduce/nullify some projectiles by standing still
- Partial knockback reduction
- Cannot attack while blocking

### Positioning

- Distance is defense
- High ground advantage
- Platform separation
- Use environment to control space

---

## Elevation & Positioning Tactics

Height creates natural advantages and disadvantages. Vertical level design with multiple platforms, ladders, and elevation changes is central to combat.

### High Ground Advantage

- Ranged attacks easier to land from above
- Voice attacks hit downward effectively
- Enemies must jump or climb to reach you
- Risk: Smaller platforms, easier to fall or be knocked off

### Low Ground

- Vulnerable to overhead attacks
- Must crouch to avoid some attacks
- Advantage: Stability, more movement space
- Must use melee or look for cover

### Narrow Passages

- Tight platform spacing forces careful positioning
- Knockback is more dangerous (less room to recover)
- Enemies can be funneled into chokepoints
- Use environment (crates, walls) as cover

### Tactical Positioning Principles

- High platforms = advantage but risk
- Stay near platforms for escape routes
- Never corner yourself
- Use level geometry to separate enemy groups

---

## Knockback as Strategy

Knockback is not just an effect — it's a core strategic element.

### Pushing Enemies

- Sonic Cry has heavy knockback — push enemies off platforms for instant victory
- Push enemies into environmental hazards (toxic water, spikes)
- Use narrow platforms where knockback sends enemies flying
- Melee attacks push enemies toward platform edges over time

### Environmental Hazards

- Narrow platforms: knockback sends enemies off the edge
- Toxic water/spikes below: push enemies down into hazards
- Walls: push enemies into corners to trap them
- Level design rewards spatial awareness

### Taking Knockback (Player Risk)

- Charlie also gets knocked back when hit
- Can be pushed off platforms (death = restart)
- Can be pushed into corners (trapped, surrounded)
- Careful positioning is the primary defense against knockback

---

## Combat Strategies

### Defensive Play

- Use crouch to minimize damage
- Keep distance when low on health
- Use platforms for natural cover
- Backdash to create space after landing a melee hit (hit-and-run)
- Backdash through incoming attacks using the i-frames
- Voice attacks for escape (Sonic Cry pushes enemies away)
- Block stance to nullify projectiles when cornered

### Aggressive Play

- Get high ground, rain down attacks
- Use knockback to control enemy position
- Exploit enemy patterns (attack during vulnerable windows)
- Coordinate melee and ranged attacks
- Push enemies off platforms for quick kills
- Melee → backdash cancel for safe pressure (attack then immediately retreat)

### Resource Management

- Ammo is precious — not unlimited spray
- Use ranged attacks against tough enemies (RiotEnforcer, RazorHound)
- Voice attacks have long cooldowns — plan their use carefully
- Consider melee-first strategy to conserve resources
- Health pickups are limited; avoid unnecessary damage through positioning

---

## Advanced Movement Techniques

### Backdash

- Press S / Down Arrow while grounded to dash backward
- Covers ~2 tiles of distance in 0.2 seconds
- Brief invincibility at the start (~4 frames) allows dodging through attacks
- 0.6 second cooldown prevents spam but allows reactive use
- Can cancel out of melee attack recovery — land a hit, then immediately backdash to safety
- Does NOT work in air, while climbing, while crouching, or during knockback
- Slight upward hop during the dash keeps Charlie off the ground briefly
- Use near platform edges carefully — you can backdash off a ledge

### Double Jump

- Press Space / A Button while airborne to perform a second jump
- Prerequisite: Must collect the DoubleJump ability pickup (found in medium-difficulty street levels)
- Uses the same jump_force as a ground jump — no reduced height on the second jump
- Maximum 2 jumps per airborne sequence (1 ground jump + 1 double jump)
- Jump counter resets to 0 on landing (when `is_on_floor()` becomes true)
- Cannot double jump while climbing, during knockback, or while crouching
- Progression gate: Cathedral levels have elevated ledges at 140–180px height, only reachable with double jump
- Single-jump apex is ~104px; double-jump apex reaches ~208px, clearing cathedral platforms
- Once collected, the ability persists permanently (stored as a quest item in inventory)
- Visible in the Abilities tab of the inventory screen

### Ladder Navigation

- Up/Down arrows to climb ladders
- Left/Right to dismount
- Cannot attack while climbing (vulnerability window)
- Must climb back down or jump off
- Use ladders to reposition vertically during combat

### Momentum Control

- Running jump goes farther than standing jump
- Crouch before jumping for precision short hops
- Mid-air directional input for slight horizontal adjustment
- Landing has slight recovery (cannot act immediately — 2-frame window)

### Platform Precision

- Narrow platforms require careful positioning
- Knockback can send you flying — maintain center balance
- Practice jumping to different heights for combat repositioning
- Some platforms require multiple climbs/jumps to reach
- Higher platforms offer tactical advantage but increase fall risk
