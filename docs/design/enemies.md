# Enemy Archetypes

Quick-reference guide for all 10 enemy types in Protection Racket. Each enemy has distinct behavior patterns inspired by Zelda II's tactical combat — learn the pattern, find the opening, punish.

---

## Shared Enemy Behaviors

### Eye Tracking

All enemies have visible white eyes with black pupils that follow Charlie's position in real-time. The pupils shift up to 2 pixels toward Charlie, creating a constant "watching you" effect even when enemies are idle or patrolling. This gives enemies a sense of awareness and menace — the player always feels observed.

- Eyes are 4×4 pixel sprites (white sclera, black pupil center)
- Positioned on the enemy's head area, above the main sprite
- Pupils shift toward Charlie's world position each frame
- Eyes flip correctly when the enemy sprite flips direction
- When no player is detected, pupils return to center (neutral stare)

### Ledge Behavior

Enemies do not avoid platform edges. They believe running off a ledge is the fastest way down — they'll walk right off during patrol and charge off when chasing Charlie. This makes them feel reckless and aggressive, and allows the player to bait enemies off high platforms using positioning and knockback.

---

## Street Brute

Slow, predictable melee enforcer. The most common enemy and the first one players encounter. Patrols ground-level areas and charges when the player enters detection range.

| Stat | Value |
|------|-------|
| Health | 3 |
| Damage | 1 |
| Speed | 2 m/s |
| XP Reward | 10 |
| Cash Reward | 5 |

### Behavior Pattern

- **Patrol**: Walks back and forth along a fixed ground-level route
- **Detection**: Turns toward player and begins walking directly at them
- **Attack**: Single melee strike at close range
- **Weakness**: Slow speed, highly predictable movement, easily pushed back by knockback

### Counter-Strategy

Stay at medium distance and attack during his walk cycles. His slow approach gives plenty of time to land hits before he reaches melee range. Sonic Cry pushes him back easily, resetting the engagement. Can be knocked off platforms for instant kills.

### Best Positioning

Ground-level street areas. Appears in early/easy levels (Street type). Common in Wave 1 encounters as a teaching enemy. Found on wide platforms with plenty of room to maneuver.

---

## Riot Enforcer

Shielded tank that blocks frontal attacks. Requires patience and positioning to defeat — brute-force melee from the front won't work.

| Stat | Value |
|------|-------|
| Health | 3 |
| Damage | 2 |
| Speed | 1.5 m/s |
| XP Reward | 15 |
| Cash Reward | 8 |

### Behavior Pattern

- **Patrol**: Slow movement, shield always raised facing the player
- **Shield**: Blocks frontal attacks; requires 2 hits to break
- **Recovery**: Shield regenerates after 1.5 seconds if not destroyed
- **Vulnerability**: Fully exposed while shield is down
- **Special**: Cannot be pushed by knockback (heavy shield anchors him)

### Counter-Strategy

Circle around to attack from the side or above. Aerial attacks (jump + down attack) bypass the shield entirely. Sonic Cry knockback works despite his weight — use it to create separation or push him off platforms. Ranged attacks are effective for breaking the shield safely from distance. Attack aggressively during the 1.5s shield-down window.

### Best Positioning

Street levels and mid-difficulty encounters. Often placed on narrow platforms where flanking is difficult, forcing the player to use aerial attacks or voice abilities. Appears in multi-level combat waves alongside other enemies.

---

## Razor Hound

Fast, evasive ranged attacker that maintains distance. Throws returning blades that track back, creating a two-phase projectile threat.

| Stat | Value |
|------|-------|
| Health | 2 |
| Damage | 1 |
| Speed | 4 m/s |
| XP Reward | 12 |
| Cash Reward | 6 |

### Behavior Pattern

- **Positioning**: Keeps distance from the player at all times
- **Attack**: Throws returning blades that arc out and come back
- **Retreat**: Moves away after each attack, resetting distance
- **Projectile**: Blade tracks the player on its return arc
- **Weakness**: Low health, fragile if you close the gap

### Counter-Strategy

Dodge the blade's outgoing arc, then counter-attack immediately after he fires (brief vulnerability window). The returning blade tracks you, so keep moving laterally. Close distance aggressively — his 2 HP means one or two hits finish him. Ranged attacks are ideal since he stays at distance. Use elevated platforms to avoid blade arcs.

### Best Positioning

Elevated platforms in Cathedral levels. Often placed on higher ground where the player must climb or jump to reach. Appears in medium-hard difficulty encounters. The open space around elevated platforms gives him room to retreat.

---

## Bone Soldier

Skeletal sentinel that hovers in place and fires laser beams from its eyes. Always visible, always vulnerable. Periodically charges up (telegraphed by glowing red eyes) then fires a horizontal laser toward Charlie. Hitting it during charge-up interrupts the attack.

| Stat | Value |
|------|-------|
| Health | 4 |
| Damage | 2 |
| Speed | 0 (stationary hover) |
| XP Reward | 14 |
| Cash Reward | 7 |

### Behavior Pattern

- **Hover**: Floats gently in place with a slight bob. Does not move horizontally.
- **Charge**: Eyes glow and pulse red for 1.2 seconds — clear telegraph that a laser is coming
- **Fire**: Shoots a horizontal laser beam toward Charlie's position. Beam lasts 0.4 seconds and covers the full screen width.
- **Cooldown**: 2 seconds of idle time after firing before the next charge cycle
- **Interrupt**: Taking damage during charge or fire cancels the laser and forces a shorter cooldown
- **Always vulnerable**: No invulnerability phases — can be hit at any time

### Counter-Strategy

Attack during the 1.2s charge window to interrupt the laser before it fires. Jump over or duck under the beam if it fires (beam is narrow). Ranged attacks are safe since it doesn't move. Upthrust is effective since it hovers above ground level. Its 4 HP means it takes a few hits but it never dodges or retreats. Prioritize interrupting the charge — the laser hits hard (2 damage) and has long range.

### Best Positioning

Cathedral levels and sewer encounters. Hovers at platform height, forcing the player to deal with it while navigating other ground threats. Often placed on elevated positions where its laser covers key walkways. Pairs well with mobile enemies that pressure the player into the laser's path.

---

## Smoke Mystic

Teleporting ranged caster. Appears, attacks, vanishes, and repositions. Cannot be pinned down with conventional tactics — requires prediction and fast reactions.

| Stat | Value |
|------|-------|
| Health | 2 |
| Damage | 1 |
| Speed | 0 (teleports) |
| XP Reward | 13 |
| Cash Reward | 9 |

### Behavior Pattern

- **Appear**: Materializes at a position near the player
- **Attack**: Fires a ranged projectile immediately after appearing
- **Disappear**: Vanishes shortly after attacking
- **Reposition**: Teleports to a new location and repeats the cycle
- **Cycling**: Fast attack-cooldown loop keeps constant pressure
- **Weakness**: Low health, brief window of vulnerability while visible

### Counter-Strategy

Predict the teleport landing spot and attack immediately when he appears. His 2 HP means a single well-timed hit can end him quickly. Sonic Cry's area effect can catch him even if your positioning isn't perfect. Stay mobile to avoid his projectiles — they fire in a straight line from his appear position. Ranged attacks work well if you can react fast enough during his visible window.

### Best Positioning

Cathedral levels and late-game encounters. Appears at various elevations, often on platforms the player can't easily reach. His teleportation ignores level geometry, making him dangerous in complex multi-platform layouts. Paired with ground enemies to split the player's attention.

---

## Sewer Crawler

Low-profile ground enemy that's nearly impossible to hit with standing attacks. Exploits the game's vertical attack system — standing melee swings over his head entirely.

| Stat | Value |
|------|-------|
| Health | 2 |
| Damage | 1 |
| Speed | 3.5 m/s |
| XP Reward | 11 |
| Cash Reward | 5 |

### Behavior Pattern

- **Movement**: Crawls along the ground at moderate-fast speed
- **Profile**: Scaled down vertically — sits below standing melee hitbox
- **Attack**: Contact damage at ground level
- **Weakness**: Full damage from crouching attacks
- **Limitation**: Cannot climb or jump — ground-only threat

### Counter-Strategy

Crouch and attack — this is the intended counter. Standing melee will miss entirely. Crouching melee hits him cleanly for full damage. Alternatively, use ranged attacks from elevated platforms where he can't reach. Aerial down-attacks also work if timed correctly. His fast speed (3.5 m/s) means he closes distance quickly, so react early.

### Best Positioning

Sewer levels exclusively. Found on ground-level grate platforms and pipe walkways. Often appears in groups to force the player into sustained crouching combat. Placed in areas with limited vertical escape to maximize his ground-level threat. Common in early-to-mid sewer encounters.

---

## Floating Watcher

Flying enemy that swoops randomly across the screen dropping brown bags on Charlie. Ignores gravity entirely and flies in unpredictable patterns, periodically releasing damaging bags that fall straight down. A persistent aerial threat that forces the player to stay mobile.

| Stat | Value |
|------|-------|
| Health | 3 |
| Damage | 1 |
| Speed | 4.5 m/s (flying) |
| XP Reward | 13 |
| Cash Reward | 6 |

### Behavior Pattern

- **Flight**: Flies randomly across the screen in sweeping patterns, changing direction every 2 seconds
- **Bias**: Flight path has a slight bias toward Charlie's horizontal position — not a direct chase, but tends to drift overhead
- **Bag Drop**: Every 1.8 seconds, drops a brown bag that falls straight down with gravity
- **Bags**: Brown bags deal 1 damage on contact and have a small splash area — they don't track, just fall
- **Boundaries**: Bounces off level edges and stays within a height band above the platforms
- **Gravity**: Ignores gravity entirely — stays airborne always

### Counter-Strategy

Ranged attacks are the safest option since the Watcher stays above melee range most of the time. Jump attacks can connect when it dips low during direction changes. Keep moving laterally to avoid the falling bags — they drop straight down from the Watcher's position, so don't stand directly beneath it. Its 3 HP means two or three ranged shots finish it. The bags are the real threat in multi-enemy encounters since they force constant repositioning.

### Best Positioning

Cathedral levels at medium-hard difficulty. Flies above platform areas where the player is fighting ground enemies, creating vertical pressure from the falling bags. Appears in later waves to complicate existing encounters. The random flight pattern means it can't be cornered or predicted easily — the player must stay aware of its position overhead.

---

## Slide Maniac

Hyperactive melee enemy that sprints and slides unpredictably across the entire stage. Never stops moving — constantly dashing, sliding, and changing direction. Creates chaos in multi-enemy encounters by cutting across the player's escape routes.

| Stat | Value |
|------|-------|
| Health | 2 |
| Damage | 1 |
| Speed | 5.5 m/s (sprinting), 7 m/s (sliding) |
| XP Reward | 14 |
| Cash Reward | 7 |

### Behavior Pattern

- **Sprint**: Runs at high speed in a random direction, bouncing off walls and platform edges
- **Slide**: Periodically drops into a ground slide (low profile, fast, covers 3-4 tiles) — deals contact damage during the slide
- **Direction Change**: Randomly picks a new direction every 1-2 seconds; does NOT target the player directly
- **Collision**: Bounces off walls and reverses direction instead of stopping
- **Weakness**: Briefly pauses (0.4s) after each slide to stand back up — only reliable hit window

### Counter-Strategy

Don't chase him — let him come to you. His random movement means he'll cross your position frequently. Attack during the 0.4s stand-up recovery after a slide. Crouching avoids his standing sprint hitbox but NOT his slide (slide is ground-level). Use Sonic Cry to catch him mid-sprint — the area effect doesn't require precise timing. Elevated platforms are safe zones since he can't jump while sliding.

### Best Positioning

Street levels and mid-difficulty encounters. Appears on wide, flat stages with few platforms — his sliding covers maximum ground on open terrain. Often spawns in pairs to create overlapping chaos. Found in Wave 2-3 encounters alongside slower enemies to disrupt the player's rhythm.

---

## Stalker

Intelligent pursuer that uses A* pathfinding to navigate directly toward Charlie. Ignores random patrol routes — always knows where the player is and takes the shortest path through platforms, ladders, and elevation changes to reach him.

| Stat | Value |
|------|-------|
| Health | 3 |
| Damage | 2 |
| Speed | 2.5 m/s |
| XP Reward | 18 |
| Cash Reward | 10 |

### Behavior Pattern

- **Pathfinding**: Uses navigation mesh / A* routing to find the optimal path to Charlie's current position
- **Climbing**: Will use ladders, jump between platforms, and navigate elevation changes to reach the player
- **Relentless**: Never gives up pursuit — no leash range, no patrol fallback
- **Recalculation**: Updates path every 0.5 seconds to track player movement in real-time
- **Attack**: Lunges with a heavy melee strike when within 1.5 units of Charlie
- **Weakness**: Predictable path — always takes the shortest route, so the player can anticipate approach direction

### Counter-Strategy

Since the Stalker always takes the optimal path, use that predictability against him. Position yourself so his path funnels through a chokepoint or narrow platform where you can land hits as he approaches. Knockback resets his position but he immediately re-paths. Use elevation changes to buy time — he must climb ladders or jump platforms, which slows him. Sonic Cry is effective for creating distance, but he'll close the gap again quickly. Best killed fast before he corners you.

### Best Positioning

Cathedral and Sewer levels at medium-hard difficulty. Excels in complex multi-platform layouts where his pathfinding intelligence is most visible — he'll navigate routes the player might not expect. Often spawned alone or in pairs (never in large groups — too oppressive). Appears in later waves to add persistent pressure while the player deals with other threats.

---

## Gold Phantom

Rare golden-colored enemy that sprints through the level and vanishes after a short time. Carries the best power-ups in the game — defeating one before it disappears is always worth the effort. Appears with a distinct golden shimmer and audio cue.

| Stat | Value |
|------|-------|
| Health | 1 |
| Damage | 0 (does not attack) |
| Speed | 6 m/s |
| XP Reward | 25 |
| Cash Reward | 50 |
| Despawn Timer | 4 seconds |

### Behavior Pattern

- **Spawn**: Appears with a golden flash and chime sound effect — unmistakable audio/visual cue
- **Sprint**: Immediately runs at top speed in a straight line across the stage
- **Evasion**: If the player gets close (within 2 units), performs a quick dodge-roll in a random direction
- **Despawn**: After 4 seconds, flickers rapidly for 1 second then vanishes completely — cannot be hit after vanishing
- **No Attack**: Does not deal damage or target the player — purely a loot target
- **Drops**: Always drops a rare power-up on death (health upgrade, ammo capacity increase, weapon unlock, or unique ability token)

### Counter-Strategy

React immediately when you hear the spawn chime — you have 4 seconds total. Ranged attacks are the safest bet since he moves too fast to reliably melee. Position yourself in his sprint path and time a melee swing as he passes. Sonic Cry's area effect can catch him if he's within range. Do NOT chase him across the stage — you'll waste time and he'll dodge. Predict his straight-line path and intercept. His 1 HP means any hit kills him instantly.

### Best Positioning

Appears in ALL level types but is always rare (max 1 per level, ~20% spawn chance). Spawns mid-level during combat encounters — forces the player to make a split-second decision: deal with current threats or break off to chase the Gold Phantom. Never spawns during boss fights. Spawn location is always at a screen edge, and he runs toward the opposite edge.

### Drop Table

| Drop | Chance | Effect |
|------|--------|--------|
| Heart Container | 25% | Permanent +1 max HP |
| Ammo Belt | 25% | Permanent +10 max ammo |
| Rare Weapon Token | 20% | Unlocks a weapon at the shop |
| Voice Shard | 15% | Reduces voice ability cooldown by 1s (permanent) |
| Gold Bar | 15% | +200 cash (massive payout) |

---

## Quick Reference Table

| Enemy | HP | DMG | Speed | XP | Cash | Key Weakness |
|-------|-----|-----|-------|-----|------|--------------|
| Street Brute | 3 | 1 | 2 | 10 | 5 | Slow, predictable, easy knockback |
| Riot Enforcer | 3 | 2 | 1.5 | 15 | 8 | Flanking, aerial attacks bypass shield |
| Razor Hound | 2 | 1 | 4 | 12 | 6 | Low HP, vulnerable after throwing |
| Bone Soldier | 4 | 2 | 0 | 14 | 7 | Interrupt charge, always hittable |
| Smoke Mystic | 2 | 1 | 0 | 13 | 9 | Brief visible window, low HP |
| Sewer Crawler | 2 | 1 | 3.5 | 11 | 5 | Crouch attacks, can't climb |
| Floating Watcher | 3 | 1 | 4.5 | 13 | 6 | Ranged attacks, stays above melee range |
| Slide Maniac | 2 | 1 | 5.5/7 | 14 | 7 | Brief recovery after slides |
| Stalker | 3 | 2 | 2.5 | 18 | 10 | Predictable pathing, chokepoints |
| Gold Phantom | 1 | 0 | 6 | 25 | 50 | Ranged attacks, intercept sprint path |

---

## Level Type Distribution

| Level Type | Primary Enemies | Difficulty |
|------------|----------------|------------|
| Street | Street Brute, Riot Enforcer, Sewer Crawler, Slide Maniac | Easy–Medium |
| Cathedral | Razor Hound, Smoke Mystic, Floating Watcher, Stalker | Medium–Hard |
| Sewer | Sewer Crawler, Bone Soldier, Smoke Mystic, Stalker | Medium |
| All Types | Gold Phantom (rare spawn, ~20% chance per level) | N/A (loot target) |

---

## Boss Enemies

Boss fights are a focal point of Protection Racket. Every boss is a named character with a large health bar displayed at the top of the screen.

### Boss Presentation

- **Named**: Every boss has a unique name displayed on-screen (e.g., "TONY THE BUTCHER", "SISTER CARMELA", "THE DOCK KING")
- **Health Bar**: A large, prominent HP bar spans the top of the screen during boss encounters
- **Phases**: Harder bosses have multiple phases with new attack patterns at HP thresholds
- **Personality**: Each boss has distinct visual design, attack style, and implied backstory

### Boss Difficulty Tiers

Boss difficulty is determined by the bandit threat level at the POI where they spawn:

| Threat Level | Color | Boss Characteristics |
|--------------|-------|---------------------|
| Level 1 | Light gray | Single phase, slow attacks, generous windows |
| Level 2 | Yellow | Two phases, moderate speed, some combo attacks |
| Level 3 | Orange | Two-three phases, fast attacks, environmental hazards |
| Level 4 | Red | Multi-phase, aggressive, tight dodge windows |
| Level 5 | Red + "!" | Near-impossible, full moveset, minimal recovery time |

### Boss Combat Style: Bullet Hell + Melee Hybrid

Boss fights blend bullet hell projectile patterns with the game's core melee/positioning combat. Rather than pure pattern-dodging or pure melee exchanges, bosses alternate between (and sometimes combine) both styles:

- **Bullet hell phases**: Bosses emit dense projectile patterns — radial bursts, aimed spreads, sweeping arcs, and tracking shots. The player must navigate these using platforming, crouching, and precise movement. These phases test spatial awareness and pattern recognition.
- **Combat phases**: Bosses become vulnerable to melee/ranged attacks during windows between projectile barrages. The player closes distance, lands hits, and uses knockback/voice abilities. These phases test the core combat skills (positioning, timing, resource management).
- **Hybrid moments**: Higher-tier bosses layer projectiles over melee engagements — the player must dodge incoming fire while also dealing damage up close. This creates intense multi-tasking pressure.

**Phase transitions** are triggered by HP thresholds. As a boss loses health, the ratio shifts toward more bullet hell density with tighter combat windows.

### Boss Design Guidelines

- Each boss should test a specific combat skill (positioning, timing, resource management)
- Bosses should have clear telegraph animations before dangerous attacks
- Every boss must have at least one punish window per attack cycle
- Higher-tier bosses add new moves rather than just increasing damage/speed
- Boss arenas should have multiple elevation levels for tactical play
- Projectile patterns should be readable — distinct colors/shapes for different bullet types
- Bullet density scales with tier: Tier 1 uses simple aimed shots, Tier 5 fills the screen
- Safe zones should exist within bullet patterns to reward pattern recognition
- Melee punish windows shrink as bullet hell intensity increases at higher tiers

---

### Named Bosses by Location

Each POI has a unique boss encounter. These are the 20 named bosses spread across the city's districts.

---

#### PARK / RESIDENTIAL

**1. Joey the Hotdog Fiend** — *Park Pavilion*
A deranged hotdog cart vendor who weaponized his trade. Hurls scalding hotdogs like javelins, sprays mustard in wide arcs that leave slippery ground hazards, and rams with his reinforced cart. Phase 2 he lights the cart on fire and charges in figure-eight patterns.
| Stat | Value |
|------|-------|
| Health | 12 |
| Damage | 2 |
| Tier | 1 |

**2. Unc with No Teeth** — *Tenement Block*
A wiry old man with iron fists and zero quit. Fights bare-knuckle with surprising speed despite his age. Spits tobacco juice projectiles that blur the screen. Phase 2 he pulls out a belt and gains extended melee range with sweeping whip attacks. Mumbles threats you can barely understand.
| Stat | Value |
|------|-------|
| Health | 16 |
| Damage | 2 |
| Tier | 2 |

**3. Comic Book Only Man** — *Luciano's Brothel*
An obsessive collector who fights using weaponized comic book knowledge. Throws razor-sharp collector's edition comics as projectiles in fan patterns. Summons cardboard standees that act as decoys. Phase 2 he dons a homemade superhero costume and gains a glide attack from elevated platforms.
| Stat | Value |
|------|-------|
| Health | 14 |
| Damage | 2 |
| Tier | 1 |

**4. Mama Rosario** — *Residential (Row 4)*
A massive woman in a floral housecoat who rules her block with an iron rolling pin. Slams the ground creating shockwaves, throws cast-iron pans in arcing trajectories, and calls in waves of neighborhood kids who swarm Charlie. Phase 2 she starts hurling entire furniture pieces from apartment windows above.
| Stat | Value |
|------|-------|
| Health | 20 |
| Damage | 3 |
| Tier | 2 |

---

#### COMMERCIAL

**5. Slick Vinnie** — *Club Nero*
A greased-up club promoter in a sharkskin suit. Fights with a switchblade comb and weaponized cologne sprays that create lingering poison clouds. Slides across the dance floor at high speed. Phase 2 the disco ball drops and fires rotating laser beams while Vinnie attacks from the strobing darkness.
| Stat | Value |
|------|-------|
| Health | 18 |
| Damage | 2 |
| Tier | 2 |

**6. The Pawnbroker** — *Pawn Shop*
A hunched figure behind bulletproof glass who fights using repossessed weapons. Cycles through different attack types each phase — baseball bat combos, thrown jewelry (tracking projectiles), and a sawed-off shotgun spread. Phase 2 he activates the security system: ceiling-mounted turrets and electrified floor panels.
| Stat | Value |
|------|-------|
| Health | 22 |
| Damage | 3 |
| Tier | 3 |

**7. DJ Deadbeat** — *Nightclub*
A massive DJ who weaponizes sound. Sends vinyl records spinning across the arena as ricocheting projectiles. Drops bass that creates expanding shockwave rings from the subwoofers. Phase 2 he cranks the volume — the entire screen shakes, platforms vibrate loose, and the bullet patterns double in density.
| Stat | Value |
|------|-------|
| Health | 20 |
| Damage | 2 |
| Tier | 2 |

**8. Gino "Two Plates"** — *Gino's Restaurant*
A chef the size of a refrigerator who dual-wields cast iron skillets. Throws flaming dishes in radial bursts, slams his skillets together creating a stunning clang wave, and kicks boiling pots that roll across the floor. Phase 2 the kitchen catches fire — flames spread across the arena floor, shrinking safe ground while Gino gets faster.
| Stat | Value |
|------|-------|
| Health | 16 |
| Damage | 2 |
| Tier | 1 |

**9. The Loan Shark** — *Seaside Club*
A calm man in reading glasses who fights with calculated precision. Throws stacks of coins as shotgun-spread projectiles, swings a briefcase with devastating knockback, and summons debt collector goons at HP thresholds. Phase 2 he "calls in your debt" — a timer appears and if you don't deal enough damage before it expires, he heals to full.
| Stat | Value |
|------|-------|
| Health | 24 |
| Damage | 3 |
| Tier | 3 |

---

#### INDUSTRIAL

**10. Torchhead** — *Underground Garage*
A welder with his mask fused to his face. Attacks with an acetylene torch that creates sweeping flame arcs and leaves burning ground patches. Throws molten slag in lobbed trajectories. Phase 2 he overcharges his tank — the torch becomes a flamethrower with continuous streams that sweep the arena, and sparks rain from the ceiling.
| Stat | Value |
|------|-------|
| Health | 20 |
| Damage | 3 |
| Tier | 2 |

**11. Forklift Frankie** — *Warehouse*
A stocky dockworker who drives a modified forklift. Charges across the arena, lifts and throws shipping crates that shatter into debris projectiles, and uses the forks as a battering ram. Phase 2 he stacks crates to create new platforms, then rams the stacks to send avalanches of boxes cascading down. Phase 3 the forklift catches fire but he keeps driving faster.
| Stat | Value |
|------|-------|
| Health | 26 |
| Damage | 3 |
| Tier | 3 |

**12. The Rat King** — *Industrial (Row 4)*
A gaunt man in a trenchcoat made of sewn-together rat pelts. Summons waves of rats that carpet the ground (contact damage), throws rat-filled bags that burst on impact scattering in all directions, and dives underground to reposition. Phase 2 he merges with his rats — becomes a massive writhing mass that fills half the screen and fires rat projectiles in spiral patterns.
| Stat | Value |
|------|-------|
| Health | 22 |
| Damage | 2 |
| Tier | 3 |

---

#### CATHEDRAL

**13. Sister Carmela** — *The Cathedral*
A corrupt nun with a heavy iron crucifix staff. Slams the ground creating holy shockwaves, throws rosary beads in bullet-hell spiral patterns, and summons choir boys who sing damaging sound waves. Phase 2 she levitates — gains flight, rains down crucifix-shaped projectile patterns, and the stained glass windows shatter into tracking shards.
| Stat | Value |
|------|-------|
| Health | 28 |
| Damage | 3 |
| Tier | 4 |

**14. Father Confessor** — *Police Station*
A disgraced priest turned corrupt cop. Fights with a nightstick in one hand and a censer (incense burner) in the other. The censer trails poison smoke that lingers. Calls in backup (riot shield enemies) at HP thresholds. Phase 2 he enters the confessional booth — becomes invulnerable while firing through the screen, forcing the player to destroy the booth. Phase 3 he emerges enraged with faster combos.
| Stat | Value |
|------|-------|
| Health | 30 |
| Damage | 4 |
| Tier | 4 |

---

#### SEWER DISTRICT

**15. Pipe Dream Pete** — *Basement Speakeasy*
A plumber who went feral living in the sewers. Swings massive pipe wrenches, opens valves that flood sections of the arena (rising water = death plane), and throws pipe bombs that bounce off walls. Phase 2 he breaks the main line — water pressure jets fire from the walls in timed patterns while Pete attacks from above on the pipe network.
| Stat | Value |
|------|-------|
| Health | 22 |
| Damage | 3 |
| Tier | 2 |

**16. The Gator** — *Sewer District (Row 5)*
A hulking man in a leather duster who earned his name. Lunges with jaw-like bear traps on chains, does a spinning tail-sweep with a weighted chain, and submerges into sewer water to reposition (invulnerable while submerged). Phase 2 the water level rises — fewer safe platforms, and he can attack from below through the water surface with grab attacks.
| Stat | Value |
|------|-------|
| Health | 26 |
| Damage | 3 |
| Tier | 3 |

**17. Mushroom Mike** — *Sewer District (Row 0)*
A twitchy chemist who cooks in the sewer tunnels. Throws spore grenades that create expanding poison clouds, lays tripwire traps connected to explosive flasks, and huffs his own product to enter a berserk sprint. Phase 2 the lab explodes — toxic gas fills the lower half of the arena permanently, and Mike gains erratic teleport-dashes fueled by his supply.
| Stat | Value |
|------|-------|
| Health | 18 |
| Damage | 2 |
| Tier | 2 |

---

#### DOCK

**18. The Dock King** — *Harbor Storage*
A massive longshoreman with anchor-chain fists. Swings chains in wide arcs, throws cargo hooks on ropes that pull Charlie toward him, and stomps creating waves that push across the wooden dock platforms. Phase 2 a cargo ship horn blows — shipping containers drop from cranes at marked positions while the Dock King gets more aggressive. Phase 3 he wraps both chains around his fists for rapid close-range combos.
| Stat | Value |
|------|-------|
| Health | 24 |
| Damage | 3 |
| Tier | 3 |

**19. Captain Sal** — *Dock Workers*
A retired smuggler captain who fights with a harpoon gun and boat hook. Fires harpoons that pin Charlie in place briefly, sweeps with the boat hook for knockback, and calls in seagull swarms (tracking projectiles). Phase 2 he boards his tugboat — rams the dock from the water while firing mounted harpoon volleys. The player must dodge the ram and attack when the boat is stuck in the dock.
| Stat | Value |
|------|-------|
| Health | 22 |
| Damage | 3 |
| Tier | 2 |

**20. The Fishmonger** — *Dock (Row 3)*
A blood-soaked fish market butcher with cleavers in both hands. Throws fish that slide across the ground as low-profile projectiles, slams his cutting board creating ice-chip shrapnel bursts (the fish are frozen), and goes into a cleaver frenzy with rapid alternating slashes. Phase 2 he kicks open the freezer — the arena floor ices over (slippery movement), frozen fish rain from above, and his cleavers gain frost trails that leave lingering damage zones.
| Stat | Value |
|------|-------|
| Health | 20 |
| Damage | 3 |
| Tier | 2 |

---

#### CITY CENTER (NEW)

**21. Granite Gus** — *City Center Plaza*
A disgraced pro-wrestler turned enforcer who runs an underground fight ring in the plaza fountain square. Built like a concrete pillar with cauliflower ears and taped fists. Fights exclusively at close range with devastating grapple attacks — bear hugs that crush, suplexes that slam Charlie into the ground, and running lariats with massive knockback. Phase 1 he stalks forward slowly, attempting grabs with a visible wind-up (green flash on his hands). Dodging sideways at the last frame avoids the grab. Successful grabs deal heavy damage and throw Charlie across the arena. Phase 2 (below 50% HP) he starts chaining grabs — a successful grab leads into a combo throw that bounces Charlie off the ground, and he gains a ground slam that creates a shockwave requiring a jump to avoid. His grab windows tighten and he adds a feint (starts the grab animation then cancels into a different grab direction). Counter-strategy: stay at mid-range and bait his grab whiffs — he has a 1.2s recovery after a missed grab where he's fully vulnerable. Never get cornered; use the arena's elevated fountain edges to create separation.
| Stat | Value |
|------|-------|
| Health | 24 |
| Damage | 4 |
| Tier | 3 |

**22. Vermin Vicky** — *City Center Transit Hub*
A feral woman who lives in the abandoned subway tunnels beneath the transit hub, commanding an army of trained rats, pigeons, and stray cats. Wears a patchwork coat covered in bird droppings and cat hair. Never fights directly — instead summons waves of creatures that swarm from vents, ceiling grates, and drain pipes. Phase 1 she sends rat waves (ground-level, fast, low damage individually but overwhelming in numbers) and pigeon flocks (aerial, dive-bomb in patterns). Killing summons quickly is essential — if more than 8 creatures are alive simultaneously, they enter a frenzy state with doubled speed. Vicky herself darts between cover points, only vulnerable for 2 seconds after each summon command. Phase 2 (below 50% HP) she summons feral cats (tougher, 2 HP each, leap attacks) alongside the rats, and begins riding a massive sewer rat that charges across the arena. She also gains a "swarm shield" — if too many creatures cluster around her, they form a living barrier that absorbs hits. Counter-strategy: prioritize killing summons before they stack, use Sonic Cry to clear clusters, and attack Vicky during her brief summon-command vulnerability windows. Area attacks are king here.
| Stat | Value |
|------|-------|
| Health | 20 |
| Damage | 2 |
| Tier | 2 |

**23. Dead-Eye Donovan** — *City Center Clock Tower*
A disgraced police marksman who set up a sniper's nest in the clock tower overlooking the city center. Gaunt, patient, and methodical — he never rushes a shot. The arena is a vertical clock tower interior with multiple platform levels and scattered cover (gear housings, bell supports, clock face panels). Donovan perches at the top and fires high-damage rifle shots with a long wind-up: a red laser sight sweeps toward Charlie's position over 1.5 seconds, then fires. The shot deals massive damage (4) but is perfectly telegraphed. Phase 1 he fires single shots with 3-second cooldowns, and the laser telegraph gives plenty of time to find cover or move laterally. Phase 2 (below 60% HP) he speeds up — 2-second cooldowns, adds a ricochet shot that bounces off walls once, and deploys tripwire mines on platforms that explode if Charlie steps on them. Phase 3 (below 25% HP) he fires two rapid shots in succession (the second aimed where you dodged to), and the clock mechanisms activate — gears rotate creating moving platforms and cover that shifts position. Counter-strategy: use cover constantly, advance upward through the tower between shots, and close distance for melee. He's fragile up close (panics, switches to a weak pistol-whip). The fight rewards patient, methodical advancement using the environment.
| Stat | Value |
|------|-------|
| Health | 18 |
| Damage | 4 |
| Tier | 3 |

**24. Switchblade Sasha** — *City Center Back Alleys*
A former street racer turned knife fighter who moves like lightning through the narrow back alleys behind the city center shops. Lean, wiry, covered in scars, with a switchblade in each hand. She is relentlessly aggressive — attacks in rapid flurries with almost no downtime between combos. Phase 1 she dashes toward Charlie with a 3-hit slash combo (left-right-overhead) that comes out fast with only a 0.3s telegraph (blade glint). After each combo she has a tiny 0.6s recovery window before the next dash. She also performs wall-jumps off the alley walls to attack from above with diving slashes. Phase 2 (below 50% HP) her combos extend to 5 hits, she gains an afterimage dash that leaves a damaging trail, and her recovery window shrinks to 0.4s. She also starts throwing knives mid-combo (2 thrown between slashes) that force the player to dodge vertically AND horizontally simultaneously. Phase 3 (below 20% HP) she enters "blood frenzy" — constant pressure with 7-hit combos, near-instant dashes, and the arena narrows (dumpsters slide in from the edges, reducing dodge space). Counter-strategy: learn the combo rhythm and dodge the final hit to punish during recovery. Reaction time is everything — her telegraphs are short but consistent. Use the narrow alley walls for wall-jumps to escape her ground combos. Don't try to trade hits; wait for the window.
| Stat | Value |
|------|-------|
| Health | 22 |
| Damage | 3 |
| Tier | 4 |

**25. The Gridlock** — *City Center Overpass*
A deranged traffic engineer who rigged the city center overpass with an insane network of traps, barriers, and environmental hazards. Wears a hard hat and reflective vest, carries a stop-sign shield and a nail gun. The arena is a multi-lane overpass with traffic lights, jersey barriers, and wrecked cars. The Gridlock himself is invulnerable during "red light" phases — a giant traffic signal in the background dictates the fight rhythm. During RED phases (4 seconds), The Gridlock is shielded behind barriers and activates traps: cars slide across lanes, spike strips deploy, and traffic cones explode in sequence. Charlie must survive and navigate the hazards. During GREEN phases (3 seconds), barriers retract and The Gridlock is vulnerable — he panics and fires his nail gun wildly (easy to dodge, low damage). Phase 2 (below 50% HP) adds a YELLOW phase between green and red — The Gridlock charges with his stop-sign shield for a heavy ram attack during the 2-second yellow window. The trap patterns become more complex: cars come from both directions, spike strips move, and some barriers electrify. Phase 3 (below 25% HP) the signal malfunctions — rapid cycling between phases (2s red, 1.5s green, 1s yellow) and all traps activate simultaneously during red. The overpass itself starts crumbling, removing safe platforms. Counter-strategy: memorize trap patterns during red phases, maximize damage during green windows, and dodge the yellow-phase charge. Environmental awareness is paramount — the fight is a puzzle of positioning and timing around the traffic light cycle. Destroying wrecked cars during green phases removes them as red-phase hazards.
| Stat | Value |
|------|-------|
| Health | 26 |
| Damage | 3 |
| Tier | 4 |

---

### Boss Quick Reference

| # | Boss | Location | HP | DMG | Tier |
|---|------|----------|-----|-----|------|
| 1 | Joey the Hotdog Fiend | Park Pavilion | 12 | 2 | 1 |
| 2 | Unc with No Teeth | Tenement Block | 16 | 2 | 2 |
| 3 | Comic Book Only Man | Luciano's Brothel | 14 | 2 | 1 |
| 4 | Mama Rosario | Residential | 20 | 3 | 2 |
| 5 | Slick Vinnie | Club Nero | 18 | 2 | 2 |
| 6 | The Pawnbroker | Pawn Shop | 22 | 3 | 3 |
| 7 | DJ Deadbeat | Nightclub | 20 | 2 | 2 |
| 8 | Gino "Two Plates" | Gino's Restaurant | 16 | 2 | 1 |
| 9 | The Loan Shark | Seaside Club | 24 | 3 | 3 |
| 10 | Torchhead | Underground Garage | 20 | 3 | 2 |
| 11 | Forklift Frankie | Warehouse | 26 | 3 | 3 |
| 12 | The Rat King | Industrial | 22 | 2 | 3 |
| 13 | Sister Carmela | The Cathedral | 28 | 3 | 4 |
| 14 | Father Confessor | Police Station | 30 | 4 | 4 |
| 15 | Pipe Dream Pete | Basement Speakeasy | 22 | 3 | 2 |
| 16 | The Gator | Sewer District | 26 | 3 | 3 |
| 17 | Mushroom Mike | Sewer District | 18 | 2 | 2 |
| 18 | The Dock King | Harbor Storage | 24 | 3 | 3 |
| 19 | Captain Sal | Dock Workers | 22 | 3 | 2 |
| 20 | The Fishmonger | Dock | 20 | 3 | 2 |
| 21 | Granite Gus | City Center Plaza | 24 | 4 | 3 |
| 22 | Vermin Vicky | City Center Transit Hub | 20 | 2 | 2 |
| 23 | Dead-Eye Donovan | City Center Clock Tower | 18 | 4 | 3 |
| 24 | Switchblade Sasha | City Center Back Alleys | 22 | 3 | 4 |
| 25 | The Gridlock | City Center Overpass | 26 | 3 | 4 |

---

## Debug Color Reference

Each enemy type has a unique `self.modulate` color applied in `_ready()` for visual identification during testing. If an enemy is misbehaving, match its color to this table to identify the type.

| Enemy Type | Color Name | RGB Value | Visual |
|------------|-----------|-----------|--------|
| Street Brute | Red | `Color(1.0, 0.4, 0.4)` | 🟥 Warm red tint |
| Riot Enforcer | Blue | `Color(0.4, 0.5, 1.0)` | 🟦 Medium blue tint |
| Razor Hound | Orange | `Color(1.0, 0.6, 0.2)` | 🟧 Bright orange tint |
| Bone Soldier | Bone White | `Color(0.9, 0.9, 0.8)` | ⬜ Pale bone/cream tint |
| Floating Watcher | Green | `Color(0.3, 1.0, 0.4)` | 🟩 Bright green tint |
| Smoke Mystic | Purple | `Color(0.7, 0.3, 1.0)` | 🟪 Vivid purple (sprite only) |
| Sewer Crawler | Yellow-Green | `Color(0.7, 0.9, 0.2)` | 🟨 Lime/chartreuse tint |

### Boss Debug Colors

| Boss | Color Name | RGB Value | Visual |
|------|-----------|-----------|--------|
| Bouncer Bryn | Dark Red | `Color(0.8, 0.2, 0.2)` | Deep crimson |
| Brother Kalvin | Gold | `Color(1.0, 0.85, 0.3)` | Warm gold |
| Spotter Mags | Teal | `Color(0.2, 0.8, 0.7)` | Blue-green |
| The Avalanche | Ice Blue | `Color(0.5, 0.7, 1.0)` | Light icy blue |
| The Cracked Gondolier | Dark Purple | `Color(0.5, 0.2, 0.6)` | Deep violet |
| The Frost Crawler | Cyan | `Color(0.3, 0.9, 0.9)` | Bright cyan |
| The Frostbitten Concierge | Pale Blue | `Color(0.6, 0.8, 1.0)` | Soft sky blue |
| The Manager | Dark Gray | `Color(0.4, 0.4, 0.45)` | Charcoal gray |
| The Pipe Bandit | Rust | `Color(0.7, 0.35, 0.15)` | Rusty brown-orange |
| The Projectionist | Bright Yellow | `Color(1.0, 1.0, 0.3)` | Vivid yellow |
| The Reel King | Magenta | `Color(0.9, 0.2, 0.6)` | Hot pink/magenta |
| Granite Gus | Emerald Green | `Color(0.2, 0.8, 0.3)` | Rich emerald |
| Vermin Vicky | Coral | `Color(1.0, 0.5, 0.4)` | Warm coral/salmon |
| Dead-Eye Donovan | Lavender | `Color(0.7, 0.5, 0.9)` | Soft lavender |
| Switchblade Sasha | Burnt Sienna | `Color(0.8, 0.4, 0.2)` | Earthy burnt orange |
| The Gridlock | Electric Blue | `Color(0.2, 0.6, 1.0)` | Vivid electric blue |

### Notes

- Colors are applied via `self.modulate` which tints the entire node tree (sprite + eyes + eyebrows)
- Smoke Mystic uses `sprite.modulate` instead because it manipulates alpha for its teleport visibility mechanic
- These colors are for **debug/testing only** — remove or disable them before final art pass
- If an enemy appears with the default red placeholder (no tint), it means the modulate wasn't applied — check that enemy's `_ready()` function

---

### The Monster Dog (Ally Boss)

After Charlie's sabbatical, the dog companion becomes a "monster" — effectively a friendly boss-tier entity that fights alongside Charlie. It has:
- High HP pool
- Aggressive AI that targets the nearest enemy
- Heavy knockback on attacks
- Cannot be controlled directly — acts autonomously
