# NPCs — Batch 8

Design document for the eighth batch of 10 NPCs in Protection Racket. These characters populate the overworld and combat encounters, providing shops, quests, story beats, and ambient life to the city.

---

## Overview: NPC System

### NPC Categories

NPCs in Protection Racket fall into several functional categories:

- **Shopkeepers**: Sell weapons, ammo, health items, and upgrades. Some have unique inventory tied to story progress.
- **Quest Givers**: Provide side missions with branching objectives and multiple completion paths.
- **Allies**: Fight alongside Charlie in combat encounters or provide passive buffs/benefits.
- **Informants**: Offer hints, lore, and warnings about bandit movements.
- **Ambient**: Civilians who flee from combat, provide atmosphere, and may be rescued or endangered during missions.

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
- Swamp outskirts (northeast fringe)
- Subway tunnels (underground network)

---

**Note on Presence Context:** Every NPC in Protection Racket is classified into one of three presence contexts — **Overworld NPC**, **Side-Scroller Mission NPC**, or **One-Time Encounter NPC** — as defined in `game-overview.md` section 4. Each entry below carries a `Presence Context` row in its detail table and a matching column in the Quick Reference. This is independent of the older `Presence` row, which lists raw level types for narrative reference only.

---

## NPC Entries

---

### Violet Crumb

> "Tiny girl who trades in the currency of crumbs and secrets."

| Field | Value |
|-------|-------|
| **One-Line** | Child scavenger who barters information for food scraps. |
| **Location** | Town Square (Screen 4,3) — Around the old food stall ruins |
| **Appearance** | Very small sprite (10x14). Dirt-streaked face, big violet-colored eyes (natural, not dyed). Oversized adult clothes bundled and pinned. Always picking at loose threads. Carries a homemade doll made of cloth scraps named "Mr. Full." Quick-moving, hard to catch. |
| **Role** | Informant, Quest Giver, Pickpocket |
| **Presence** | Overworld, Bandit Fights (scavenging) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Knows where every food crumb in the square has fallen — trades this knowledge. Her "crumbs" are actually encrypted location hints to hidden stashes. Can pickpocket items if Charlie ignores her too long. Quest: bring her three different food items to unlock her "big secret" — a map to the old mayor's bunker. If befriended, provides discounted prices on any info. Her doll "Mr. Full" reacts to danger by curling into a ball — useful for detecting ambushes. |

---

### Father Mercyless

> "Priest whose mercy ran out years ago and never came back."

| Field | Value |
|-------|-------|
| **One-Line** | Hardened clergyman who believes redemption must be earned in blood. |
| **Location** | Cathedral District (Screen 7,4) — Back room of St. Brassus, behind the confessional |
| **Appearance** | Tall, gaunt sprite (24x30). Black cassock stained with old blood (not his). Steel-toed boots, knuckles scarred. Face permanently set in judgment. Wears a rosary made from bullet casings. Preaches from a Lectern made from a car door. Never smiles. |
| **Role** | Quest Giver, Trainer (combat), Informant |
| **Presence** | Overworld, Side-scrolling missions (Cathedral, Industrial) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Runs "confession" quests — confess your sins through completing violent tasks. Provides combat training: teaches Charlie brutal melee techniques for reputation. Knows the dark history of every faction — will share for blood offerings (complete missions his way). His "mercy" is a quest reward: complete enough tasks and he performs a special ceremony that removes one "wanted" level. Never leaves the church — sends acolytes instead. His sermons are warnings about specific bandit leaders. |

---

### The Ice Cream Coroner

> "Former morgue attendant who still wears the uniform and the frost."

| Field | Value |
|-------|-------|
| **One-Line** | Ghoul-keeper of frozen dead, selling cold secrets for warmer prices. |
| **Location** | Industrial Zone (Screen 5,2) — Old ice cream factory, walk-in freezer section |
| **Appearance** | Pale, waxy sprite (22x28). Moldy ice cream vendor uniform (striped shirt, paper hat, now green). Constant shivering, breath visible even indoors. Carries a large ice pick and a clipboard of "inventory." Unnervingly cheerful about corpses. Smells like vanilla and formaldehyde. |
| **Role** | Shopkeeper (rare medical items), Informant, Quest Giver |
| **Presence** | Overworld, Sewers (access through factory), Bandit Fights |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Specializes in "cold goods" — preserved organs, frozen vaccines, cryo-grenades. Knows the identity of every corpse in the city — can identify bandit victims. Quest: recover specific bodies from dangerous locations for "proper storage." His freezer contains ghouls he "keeps as pets" — can release them in combat. If Charlie brings him a fresh corpse, he'll identify who it belongs to. His ice cream cart (outside) sells actual ice cream — the only source in the game, gives temporary cold resistance. |

---

### Ragpicker Hollis

> "Hoarder of trash who sees treasure where others see garbage."

| Field | Value |
|-------|-------|
| **One-Line** | Scavenger king turning the city's refuse into weapons and armor. |
| **Location** | Residential District (Screen 2,3) — Back alleys behind Mildew Apartments, "the Heap" |
| **Appearance** | Short, hunchbacked sprite (18x20). Layers of rags and refuse woven into a wearable fortress. One eye hidden under a pile of cloth. Teeth made of melted bottle glass (shiny, green). Moves slowly due to accumulated weight. Leaves a trail of debris. |
| **Role** | Shopkeeper (trash-crafted gear), Quest Giver, Scavenger |
| **Presence** | Overworld, Side-scrolling missions (Residential) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "artisan" weapons and armor made from garbage — unique modifiers other shops don't have. His "Rag Armor" provides extra inventory slots (stitched pockets everywhere). Quest: bring him specific trash combinations to craft new items. If Charlie helps clean the alleys (defeat trash monsters), he reduces prices. Knows which trash piles contain hidden items. His garbage fortress is actually a mobile base — can be accessed for safe trading. |

---

### Choirgirl Esther

> "Girl whose voice carries more than melody — it carries memories."

| Field | Value |
|-------|-------|
| **One-Line** | Young singer with a supernatural gift for rewriting minds with song. |
| **Location** | Cathedral District (Screen 7,3) — Choir loft above the main hall |
| **Appearance** | Young sprite (16x20). Simple white choir robe, bare feet. Eyes that sometimes reflect other colors. Long dark hair, unbrushed. Sings constantly, even when sleeping. Carries a worn songbook with pages that look like they've been rewritten many times. |
| **Role** | Quest Giver, Ally (support), Informant |
| **Presence** | Overworld, Side-scrolling missions (Cathedral, Bandit fights) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Her songs can temporarily erase enemy aggression (like a calming hymn). Can "rewrite" NPC memories — change their disposition if Charlie provides the right song. Quest: collect songs from across the city to restore lost memories of the pre-war era. If she sings for Charlie, provides a temporary buff to all stats. Knows the location of every hidden songbook in the city. Her voice echoes even when she stops — atmospheric effect. During combat, her singing confuses enemies (reduced accuracy). |

---

### Mister Quarry

> "Stone-faced man who sells the bones of the old world."

| Field | Value |
|-------|-------|
| **One-Line** | Stone mason and grave robber selling monuments to the dead. |
| **Location** | Industrial Zone (Screen 6,2) — Old quarry yard, stonecutting shed |
| **Appearance** | Massive, blocky sprite (28x32). Permanent scowl carved into his face (literally — scars from stone dust). Leather apron covered in chalk dust. Massive hands, calloused from years of cutting. Speaks in short, clipped sentences. Always measuring. |
| **Role** | Shopkeeper (stone weapons, armor), Quest Giver, Informant |
| **Presence** | Overworld, Side-scrolling missions (Industrial, Quarry) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells stone-based weapons: sledgehammers, clubs, and decorative armor pieces. His "monuments" are actually pre-war gravestones — contain hidden compartments with items. Quest: retrieve specific stone slabs from bandit-controlled cemeteries. His stone structures can be used as safe cover during combat. Knows where the old cemeteries are — sells maps. If Charlie commissions a monument (pays in stones), he provides a permanent defense bonus. His yard contains a secret tunnel to the sewers. |

---

### The Breadline Baron

> "Man at the front of every line, controlling who eats and who doesn't."

| Field | Value |
|-------|-------|
| **One-Line** | Rationing king who decides queue order for survival itself. |
| **Location** | Black Market Docks (Screen 1,4) — The Breadline, main queue area |
| **Appearance** | Medium sprite (22x26). Expensive coat, patched and dirty. Fat from stolen rations. Carries a clipboard with the "official" queue list. Has "security" (two large bodyguards). Always eating something. Smiles with food in his mouth. |
| **Role** | Shopkeeper (rations), Quest Giver, Antagonist |
| **Presence** | Overworld, Side-scrolling missions (Docks) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Controls food distribution — his "breadline" is the only legal food queue. Sells premium rations and "skip-the-line" passes. Quest: manipulate the queue to help his allies or harm his enemies. His prices fluctuate based on "supply and demand" (which he controls). If crossed, he closes the breadline entirely — all food vendors raise prices. Can arrange "accidents" for those who skip queue. His bodyguards can be bribed to defect. |

---

### Moth-Eaten Selene

> "Elderly woman whose body is failing but whose mind consumes everything."

| Field | Value |
|-------|-------|
| **One-Line** | Book-obsessed ghoul reading her way through the apocalypse. |
| **Location** | Residential District (Screen 2,4) — Abandoned library, reading nook |
| **Appearance** | Frail sprite (18x22). Severely hunched, wrapped in moth-eaten blankets. Glasses held together by string and hope. Pages literally falling out of her clothing (she wears them). Carries three books at all times. Speaks in quotations. Eyes like searchlights. |
| **Role** | Informant, Quest Giver, Lorekeeper |
| **Presence** | Overworld, Side-scrolling missions (Library, Sewers) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Has read every book in the library — provides lore, historical context, secret passages. Her "moth-eaten" state actually means she's partially ghoul (slow aging). Quest: find specific books from pre-war locations — rewards unique items. If Charlie brings her intact books, she shares their contents. Knows secret passwords to hidden areas in the city. During combat, uses books as weapons (throws heavy tomes). Her library connects to the sewer system — can provide escape routes. |

---

### Rustwater Abe

> "Fisherman of toxic waters who catches more than fish."

| Field | Value |
|-------|-------|
| **One-Line** | Mutated angler selling irradiated catch from the poisoned canals. |
| **Location** | Swamp Outskirts (Screen 8,2) — Rusting boat on the edge of the Mire |
| **Appearance** | Weathered sprite (24x26). Green-tinged skin from decades of swamp water. Waders held together with wire. Carries a rusted fishing rod and a bucket of "catch." Extra fingers on one hand (radiation mutation). Never takes off his hat — fused to his skull. Speaks in waterlogged gurgles. |
| **Role** | Shopkeeper (mutated fish, remedies), Quest Giver, Guide |
| **Presence** | Overworld, Swamp, Side-scrolling missions (Canals, Swamp) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "rustwater specials" — mutated fish that provide temporary mutations (gills, night vision). His fish bites are a hazard but can be trained. Quest: catch the "legendary" swamp creature — leads to secret area. Knows all canal routes — provides navigation. If Charlie eats his fish, gains temporary radiation resistance but also slight mutation risk. His boat is the only transport to certain swamp locations. His catch includes "junk" that's actually valuable scrap. |

---

### The Funeral Baker

> "Pastry chef of the dead, sugar-coating grief since the bombs fell."

| Field | Value |
|-------|-------|
| **One-Line** | Mourning pastry chef serving funeral sweets to the grieving and guilty. |
| **Location** | Cathedral District (Screen 7,5) — Old funeral home, converted to bakery |
| **Appearance** | Medium sprite (20x24). Black apron over a white shirt, powdered with sugar and ash. Sad, gentle face. Carries a tray of black-frosted cupcakes topped with skull-shaped sprinkles. Always smells like burnt sugar and lilies. Has a collection of empty coffins in the back — used for storage. |
| **Role** | Shopkeeper (food, memorial items), Quest Giver, Informant |
| **Presence** | Overworld, Side-scrolling missions (Cathedral, Residential) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "memorial pastries" — provide health AND temporary morale boost. His black-frosted items cure madness (psychological damage). Quest: deliver pastries to specific mourners — reveals secret grudges and secrets. Knows everyone who's lost someone — gossip network. If Charlie brings him proof of a wrongful death, he provides free food for life. His funeral home basement connects to catacombs — secret passage. His cupcakes have hidden compartments — can smuggle items. |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| Violet Crumb | Informant, Pickpocket | Town Square (4,3) | Overworld, Bandit fights | Overworld NPC | Info trading, hidden stashes |
| Father Mercyless | Trainer, Informant | Cathedral (7,4) | Overworld, Cathedral | Overworld NPC | Combat training, redemption quests |
| The Ice Cream Coroner | Shopkeeper, Informant | Industrial (5,2) | Overworld, Sewers | Overworld NPC | Frozen goods, corpse identification |
| Ragpicker Hollis | Shopkeeper, Scavenger | Residential (2,3) | Overworld, Residential | Overworld NPC | Trash-crafted gear |
| Choirgirl Esther | Ally, Lorekeeper | Cathedral (7,3) | Overworld, All missions | Overworld NPC | Mind-affecting songs |
| Mister Quarry | Shopkeeper, Informant | Industrial (6,2) | Overworld, Quarry | Overworld NPC | Stone weapons, monuments |
| The Breadline Baron | Shopkeeper, Antagonist | Docks (1,4) | Overworld, Docks | Overworld NPC | Food distribution control |
| Moth-Eaten Selene | Informant, Lorekeeper | Residential (2,4) | Overworld, Library | Overworld NPC | Book lore, secret passages |
| Rustwater Abe | Shopkeeper, Guide | Swamp (8,2) | Overworld, Swamp | Overworld NPC | Mutated fish, canal routes |
| The Funeral Baker | Shopkeeper, Informant | Cathedral (7,5) | Overworld, Cathedral | Overworld NPC | Memorial food, secret passages |

---

## Future Batches

This is Batch 8 of the NPC roster. Future batches will introduce:

- **Additional District NPCs** (each new map area gets 5-10 characters)
- **Bandit Faction Leaders** (tied to territorial control)
- **Traveling Merchants** (move between districts on schedules)
- **Hidden/Secret NPCs** (unlockable through specific actions)
- **Companion NPCs** (follow Charlie on overworld, join in combat)

Each batch will follow this format with consistent structure and cross-references to existing systems.