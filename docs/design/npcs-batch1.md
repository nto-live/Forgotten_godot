# NPCs — Batch 1

Design document for the first batch of 10 NPCs in Protection Racket. These characters populate the overworld and combat encounters, providing shops, quests, story beats, and ambient life to the city.

---

## Overview: NPC System

### NPC Categories

NPCs in Protection Racket fall into several functional categories:

- **Shopkeepers**: Sell weapons, ammo, health items, and upgrades. Some have unique inventory tied to story progress.
- **Quest Givers**: Provide side missions with branching objectives and multiple completion paths.
- **Allies**: Fight alongside Charlie in combat encounters or provide passive buffs/benefits.
- **Informants**: Offer hints, lore, and warnings about bandit movements.
- **ambient**: Civilians who flee from combat, provide atmosphere, and may be rescued or endangered during missions.

### NPC Presence

NPCs appear in different gameplay contexts:

| Context | Description |
|---------|-------------|
| **Overworld** | Top-down sprite walking around city screens. Interactable for dialogue, shops, quests. |
| **Side-Scrolling Missions** | Appear in specific combat levels as allies, quest objectives, or shop NPCs in safe zones. |
| **Sewers** | Sewer-dwelling NPCs in underground levels, often traders of illicit goods or hidden quests. |
| **Bandit Fights** | Some NPCs can be rescued from bandit encounters; others may be held hostage. |

### Relationship System

- NPCs track player interaction history (dialogue choices, quests completed, items given)
- Relationship tiers: **Stranger** → **Known** → **Friendly** → **Trusted** → **Ally**
- Higher tiers unlock better shop prices, secret quests, and unique items
- Relationship is built through dialogue, not combat — choices matter

### Overworld Placement

The overworld is an 8×6 grid of 48 screens. NPCs are distributed across the city with logical placement:
- Church/cathedral area (southeast)
- Town square / law enforcement (central)
- Residential district (northwest)
- Industrial/refinery zone (northeast)
- Black market / docks (southwest)
- School district (east)

**Note on Presence Context:** Every NPC in Protection Racket is classified into one of three presence contexts — **Overworld NPC**, **Side-Scroller Mission NPC**, or **One-Time Encounter NPC** — as defined in `game-overview.md` section 4. Each entry below carries a `Presence Context` row in its detail table and a matching column in the Quick Reference. This is independent of the older `Presence` row, which lists raw level types (Overworld, Sewers, Bandit Fights, Side-scrolling missions) for narrative reference only.

---

## NPC Entries

---

### Father Morrow

> "A burned-out priest who blesses handguns before choir practice."

| Field | Value |
|-------|-------|
| **One-Line** | Blesses weapons for a fee; delivers sermons on violence. |
| **Location** | Cathedral District (Screen 7,4) — Inside St. Brassus Cathedral |
| **Appearance** | Tall, gaunt sprite (24x32). Worn black cassock with missing buttons. Deep-set eyes, receding hairline, perpetual exhaustion. Cross necklace tarnished green. Hands shake slightly when holding objects. |
| **Role** | Shopkeeper (weapon blessing service), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (Cathedral interiors) |
| **Presence Context** | Side-Scroller Mission NPC |
| **Unique Behaviors** | Offers "blessing" upgrades that add +1 damage to weapons for 24 in-game hours. Performs brief liturgical chant during transaction. May ask Charlie to retrieve stolen communion wine as a quest. |

---

### Pie Widow Elsin

> "Sells radioactive flower pies from a cracked church kitchen."

| Field | Value |
|-------|-------|
| **One-Line** | Black-market pie vendor with glowing pastries. |
| **Location** | Cathedral District (Screen 7,3) — Back alley behind St. Brassus |
| **Appearance** | Stocky sprite (20x24). Flour-dusted apron over mourning black dress. Face hidden behind hair curtain. Hands always covered in colored dust. Wheelchair or crutch (leg injury implied). Carts full of unnaturally bright pies. |
| **Role** | Shopkeeper (consumables, status effects), Ally |
| **Presence** | Overworld, Sewers (hidden market) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "flower pies" that provide temporary effects: glow in dark, radiation resistance, increased pickup radius. Her pies are technically illegal but widely consumed. Will hide Charlie from patrols if relationship is Trusted+. |

---

### Little Saint Kev

> "Twelve-year-old choirboy with brass knuckles and perfect pitch."

| Field | Value |
|-------|-------|
| **One-Line** | Devastating child fighter who can shatter enemies with song. |
| **Location** | Cathedral District (Screen 7,4) — Choir loft of St. Brassus |
| **Appearance** | Small sprite (16x20). Choir robes splattered with urban grime. Receding hairline (bald from stress). Tiny brass knuckles glinting in robe pocket. Eyes permanently narrowed into a glare. Carries a tuning fork as weapon. |
| **Role** | Ally (combat), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (Cathedral, Choir events) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Can join Charlie in combat as an AI ally during Cathedral missions. His "Screaming Psalm" attack deals sonic damage to all enemies on screen. Provides the "opera training" side quest — teaches Charlie new voice abilities if Charlie can beat him in a singing contest (rhythm minigame). |

---

### Marshal Gentry

> "Local lawman who rides a mobility scooter armored with scrap steel."

| Field | Value |
|-------|-------|
| **One-Line** | Unofficial town constable with vehicular firepower. |
| **Location** | Town Square (Screen 4,3) — Central plaza near the courthouse |
| **Appearance** | Portly sprite (24x24) on modified mobility scooter. Badge (bent, barely readable) pinned to chest. Welding goggles pushed up on forehead. Scooter has license plate reading "THE LAW." Basket full of confiscated items. |
| **Role** | Quest Giver, Informant, Ally |
| **Presence** | Overworld, Bandit Fights (reinforcement calls) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Acts as early-game quest hub — directs Charlie to other NPCs. Will call in "reinforcements" (other NPC allies) during bandit fights if spoken to beforehand. Runs a "lost and found" quest — return confiscated items for rewards. His scooter can be upgraded through side quests. |

---

### The Crumb Butcher

> "Black-market baker who cuts pies with a combat knife."

| Field | Value |
|-------|-------|
| **One-Line | Illicit pastry dealer with a dangerous side business. |
| **Location** | Black Market Docks (Screen 1,5) — Hidden basement bakery |
| **Appearance** | Large, intimidating sprite (28x32). Blood-stained apron over suspenders. Missing several fingers (implied pie-related accident). Perpetual scowl. Keeps a combat knife sheathed on belt alongside rolling pin. Flour-dusted everywhere. |
| **Role** | Shopkeeper (weapons, ammo, black market goods), Quest Giver |
| **Presence** | Overworld, Sewers (via hidden entrance) |
| **Presence Context** | Side-Scroller Mission NPC |
| **Unique Behaviors** | Sells high-tier weapons unavailable elsewhere. Her "crumb bullets" (pie-filled shells) deal splash damage. Runs an illegal fighting ring quest — Charlie must fight through contestants in her basement. Relationship determines shop inventory quality. Warning: cross her and she sends assassins. |

---

### Miss Lattice

> "Schoolteacher who keeps a shotgun under the chalkboard."

| Field | Value |
|-------|-------|
| **One-Line** | Armed educator protecting her students by any means necessary. |
| **Location** | School District (Screen 6,2) — Abandoned Public School 7 |
| **Appearance** | Stern sprite (20x28). Gray hair in tight bun, reading glasses perched on nose. Cardigan with chalk dust. Stenciled "MRS. LATTICE" on desk nameplate. When angry, veins visibly pulse on forehead. |
| **Role** | Quest Giver, Ally |
| **Presence** | Overworld, Side-scrolling missions (School, Bandit fights) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Runs the "protect the children" questline — bandits target the school; Charlie must defend it across multiple missions. Her shotgun deals massive knockback but has limited ammo. If Charlie saves enough students, she unlocks the "detention hall" safe room in the school — a save point and supply cache. Will join combat if school is under direct attack. |

---

### Candlemouth Joan

> "Woman whose teeth glow from refinery runoff."

| Field | Value |
|-------|-------|
| **One-Line** | Chemically enhanced resident of the industrial fringe. |
| **Location** | Industrial Zone (Screen 8,2) — Refinery outskirts, near toxic pools |
| **Appearance** | Tall, lanky sprite (20x32). Radiation-scarred skin with strange glowing patches. Teeth perpetually visible — they glow soft green in darkness. Wears repurposed refinery hazmat suit, now civilian clothes. Speaks with a faint green mist. |
| **Role** | Informant, Quest Giver |
| **Presence** | Overworld, Sewers (toxic areas) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Knows secret passages through the sewers that other NPCs don't mention. Her teeth light up when she's lying — useful for detecting deception in dialogue choices. Provides a quest to investigate illegal dumping at the refinery. Radiation resistance items available as rewards. Her glow attracts certain enemies. |

---

### Benny the Bellringer

> "Church kid carrying a revolver in a hymnbook holster."

| Field | Value |
|-------|-------|
| **One-Line** | Orphaned steeplejock with deadly literary tastes. |
| **Location** | Cathedral District (Screen 7,4) — St. Brassus bell tower |
| **Appearance** | Skinny sprite (16x28). Severely malnourished frame. Choir robes far too large. Carries a worn hymnbook with a custom gun holster cut into the spine. Never speaks above a whisper. Eyes constantly darting. |
| **Role** | Ally (combat), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (Cathedral tower, steeple climbs) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Provides ranged support in combat — his revolver has perfect accuracy but low fire rate. The hymnbook contains hidden maps to secret areas. His "Ring Out" ability uses the bell to stun enemies in range. Quest: retrieve his stolen family bible from bandits. If completed, he becomes a permanent combat ally in Cathedral missions. |

---

### Old Bloom Pike

> "Farmer growing illegal flower strains in grave soil."

| Field | Value |
|-------|-------|
| **One-Line** | Grave gardener cultivating banned botanical wonders. |
| **Location** | Graveyard District (Screen 3,1) — Abandoned cemetery plots |
| **Appearance** | Ancient, hunched sprite (20x24). Straw hat covering most of face. Overalls covered in dirt and pollen. Multiple gardening tools stuck in belt. Hands permanently stained various colors. Soil always under fingernails. |
| **Role** | Shopkeeper (consumables, botanical items), Quest Giver |
| **Presence** | Overworld, Sewers (hidden grow houses) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "grave flowers" — plants with various effects: healing petals, smoke-screen blooms, enemy-attracting pollen. His gardening uses soil from actual graves (implied). Runs quests to retrieve rare seeds from bandit-controlled greenhouses. His flowers can be planted in overworld as traps for enemies. |

---

### Mother Static

> "Pirate-radio nun broadcasting sermons and weather alerts."

| Field | Value |
|-------|-------|
| **One-Line** | Rogue broadcaster merging faith with static-filled airwaves. |
| **Location** | Radio Tower (Screen 5,1) — Old broadcast tower on rooftop |
| **Appearance** | Medium sprite (20x28). Traditional nun habit heavily modified with radio equipment. Headset permanently attached. Wires trailing from sleeves. A perpetual electrical hum surrounds her. Eyes have a slight flicker (like a bad signal). |
| **Role** | Informant (global alerts), Quest Giver, Ally (radio support) |
| **Presence** | Overworld, Side-scrolling missions (anywhere with radio) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Her radio broadcast plays across the entire overworld — provides warnings about bandit movements, weather changes, and story hints. During combat, she can broadcast a "static scream" that stuns enemies in the current level (cooldown: 5 minutes). Quest: repair her broadcast tower after bandits damage it. Once repaired, she provides real-time tactical intel during missions. |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| Father Morrow | Shopkeeper, Quest Giver | Cathedral (7,4) | Overworld, Cathedral missions | Side-Scroller Mission NPC | Weapon blessing service |
| Pie Widow Elsin | Shopkeeper, Ally | Cathedral (7,3) | Overworld, Sewers | Overworld NPC | Status effect pies |
| Little Saint Kev | Ally, Quest Giver | Cathedral (7,4) | Overworld, Cathedral missions | Overworld NPC | Combat ally, voice abilities |
| Marshal Gentry | Quest Giver, Informant | Town Square (4,3) | Overworld, Bandit fights | Overworld NPC | Quest hub, reinforcements |
| The Crumb Butcher | Shopkeeper, Quest Giver | Docks (1,5) | Overworld, Sewers | Side-Scroller Mission NPC | Black market, fighting ring |
| Miss Lattice | Quest Giver, Ally | School (6,2) | Overworld, School missions | Overworld NPC | Protect students |
| Candlemouth Joan | Informant, Quest Giver | Industrial (8,2) | Overworld, Sewers | Overworld NPC | Secret passages |
| Benny the Bellringer | Ally, Quest Giver | Cathedral (7,4) | Overworld, Cathedral tower | Overworld NPC | Ranged support, maps |
| Old Bloom Pike | Shopkeeper, Quest Giver | Graveyard (3,1) | Overworld, Sewers | Overworld NPC | Botanical items |
| Mother Static | Informant, Quest Giver | Radio Tower (5,1) | Overworld, All missions | Overworld NPC | Global alerts, combat support |

---

## Future Batches

This is Batch 1 of the NPC roster. Future batches will introduce:

- **The Woman** (Central Park, main story NPC, kidnapped event)
- **Bandit Bosses** (per POI, tied to threat level system)
- **Additional Shopkeepers** (weapon upgrades, vehicle modifications)
- **Story-Critical NPCs** (Charlie backstory, romantic options)
- **Hidden/secret NPCs** (unlockable through specific actions)

Each batch will follow this format with consistent structure and cross-references to existing systems.