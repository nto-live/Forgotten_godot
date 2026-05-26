# NPCs — Batch 7

Design document for the seventh batch of 10 NPCs in Protection Racket. These characters populate the overworld and combat encounters, providing shops, quests, story beats, and ambient life to the city.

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

### The Hymnal Widow

> "A gray-haired woman who remembers every song from before the bombs."

| Field | Value |
|-------|-------|
| **One-Line** | Preserves pre-war church songs; sings to calm the desperate. |
| **Location** | Cathedral District (Screen 7,4) — Ruined choir benches in St. Brassus basement |
| **Appearance** | Elderly sprite (20x28). Wispy gray hair held with a bent hairpin. Worn black mourning dress (decades old). Hands perpetually folded as if in prayer. Face lined with sorrow but eyeskind. Carries a tattered hymnbook with pages held together by tape. |
| **Role** | Informant, Quest Giver, Ambient |
| **Presence** | Overworld, Side-scrolling missions (Cathedral) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Knows the lyrics to "every hymn ever written" — provides lore and historical context. Her singing has a calming effect: nearby NPCs (including Charlie) recover sanity faster during missions. Quest: retrieve a stolen hymnbook from bandits. If completed, she teaches Charlie "Lullaby of the Wastes" — a song that pacifies certain enemies temporarily. Will whisper locations of hidden caches in exchange for listening to her sing. |

---

### Switchblade Theo

> "Thirteen-year-old with a knife collection and a death wish."

| Field | Value |
|-------|-------|
| **One-Line** | Knife-obsessed middle-schooler who trades in antique blades. |
| **Location** | School District (Screen 6,2) — Abandoned School 7, classroom 3B |
| **Appearance** | Skinny preteen sprite (14x18). Oversized hoodie covered in knife pocket patches. Wild curly hair that never gets cut. Fidgety, never stands still. Wears multiple knife sheaths on belt, forearms, and inside jacket. Eyes light up at the sight of sharp objects. |
| **Role** | Shopkeeper (knives, blades), Quest Giver |
| **Presence** | Overworld, Bandit Fights |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Trades antique knives unavailable anywhere else in the city. His collection includes pre-war switchblades, bayonets, and ceremonial blades. Runs the "Sharpest Blade" quest — bring him rare knife designs from bandit leaders. His knives have unique modifiers (bleed chance, parry bonus). If threatened, he throws a knife with surprising accuracy — deals minor damage but stuns. Will follow Charlie into bandit fights if befriended (acts as ranged support). |

---

### Pie King Roland

> "The flour tyrant who feeds the city or starves it on a whim."

| Field | Value |
|-------|-------|
| **One-Line** | Crime lord controlling all wheat and grain entering the city. |
| **Location** | Black Market Docks (Screen 1,5) — Warehouse 7, "The Bakery" |
| **Appearance** | Large, imposing sprite (28x32). Gold-plated pocket watch on chains. Flour-dusted suit jacket (never removed). Face like a collapsed pie. Multiple bodyguards always nearby. Sits on a throne made of stacked flour sacks. |
| **Role** | Shopkeeper (food, rations), Quest Giver, Antagonist |
| **Presence** | Overworld, Side-scrolling missions (Docks, Warehouse fights) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Controls all flour shipments into the city — starvation is his weapon. Sells bulk food rations and "enriched flour" (provides status resistance). Runs the "Flour War" questline — help him eliminate rival suppliers or work with others to break his monopoly. His prices are high unless you complete jobs for him. Cross him and he places a bounty on Charlie. Relationship with him affects food prices city-wide. |

---

### Moss-Eyed Ruth

> "Swamp guide whose eyes went green years ago and never stopped."

| Field | Value |
|-------|-------|
| **One-Line** | Fungal-ridden guide navigating the toxic marshlands. |
| **Location** | Swamp Outskirts (Screen 8,1) — Boat dock at the Mire |
| **Appearance** | Weathered sprite (22x26). Green-brown skin from years in the swamp. Bright green fungal patches around eyes (hence the name). Waders covered in mud and lichen. Crooked walking stick topped with a taxidermied frog. Speaks slowly, as if her words are growing. |
| **Role** | Guide, Shopkeeper (herbal remedies), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (Swamp, Sewers) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** |唯一 knows safe paths through the swamp — other guides get lost or eaten. Sells "bog medicine" — herbal remedies that cure poison, radiation, and disease. Her fungal growths allow her to see in toxic fog (provides navigation hints during swamp missions). Quest: retrieve her lost husband from a flooded bunker. If completed, she provides permanent 20% resistance to poison damage. Her boat can be hired to reach otherwise inaccessible areas. |

---

### The Broken Referee

> "Old sports official who now settles gang disputes with a whistle."

| Field | Value |
|-------|-------|
| **One-Line** | Former ref enforcing unwritten rules among the city's factions. |
| **Location** | Town Square (Screen 4,3) — Under the bleachers at the ruined stadium |
| **Appearance** | Short, thick sprite (24x20). Old striped referee shirt (faded, patched). Whistle permanently around neck. Face beat red from years of screaming rulings. Carries a battered rulebook and a baseball bat "for extra innings." Legs bow inward from old injuries. |
| **Role** | Informant, Mediator (faction quests), Quest Giver |
| **Presence** | Overworld, Bandit Fights (arbitration), Sewers |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Acts as neutral ground between gangs — can broker truces or arrange "fair fights." Knows the "rules" of the streets: who owes what, who's cheating, who's fair game. Runs the "Code of the Streets" questline — enforce referee rulings on rival factions. His whistle can call a "timeout" in combat (enemies stop attacking for 5 seconds, once per fight). If Charlie breaks his rules, hostile factions get permanent aggression boosts. |

---

### Choirboy Rex

> "Eight-year-old with a revolver he can barely hold."

| Field | Value |
|-------|-------|
| **One-Line** | Tiny kid toting a gun too big for him, looking for his father. |
| **Location** | Cathedral District (Screen 7,3) — Alley behind St. Brassus |
| **Appearance** | Tiny sprite (12x16). Giant pre-war revolver (nearly as big as his torso). Choir robe cinched with a belt to keep it up. Tear-streaked face, determined expression. Keeps the gun unloaded "because Mama said so" — ammo is in a separate pouch. Barely comes up to Charlie's waist. |
| **Role** | Quest Giver, Target (rescue objective) |
| **Presence** | Overworld, Bandit Fights (kidnapped) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | His revolver deals massive damage but has terrible accuracy (player cannot aim it properly). Quest: find his missing father — leads into a multi-mission storyline. If rescued from bandits repeatedly, he becomes an ambient NPC who follows Charlie at a distance. His presence triggers unique dialogue with other cathedral NPCs. Will not fire the gun unless explicitly told it's okay by an adult NPC. |

---

### Sister Alloy

> "Cybernetic nun who traded her hands for baking proficiency."

| Field | Value |
|-------|-------|
| **One-Line** | Robotic baker with mechanical hands that never get burned. |
| **Location** | Cathedral District (Screen 7,4) — St. Brassus kitchen, back room |
| **Appearance** | Medium sprite (20x26). Traditional nun habit with exposed mechanical forearms. Steel hands with interchangeable attachments (rolling pin, dough scraper, oven mitt). Wires trailing from where ears would be (hearing implants). Facekind but unsettling. Burn scars on shoulders (pre-cybernetics). |
| **Role** | Shopkeeper (food, mechanical upgrades), Quest Giver, Ally |
| **Presence** | Overworld, Side-scrolling missions (Cathedral, Industrial) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells both food and basic cybernetics (cannot install them but provides parts). Her mechanical hands allow her to craft during conversation — instant item creation. Runs the "Faith and Steel" quest — help her recover stolen cybernetics parts. If Charlie has low health, she offers free food. Her robotic nature makes her immune to certain status effects (burn, shock). During combat, she can temporarily equip oven-based weapons. |

---

### Mildew Kate

> "Landlady who collects rent in canned goods and silence."

| Field | Value |
|-------|-------|
| **One-Line** | Apartment complex manager with a nose for non-payment. |
| **Location** | Residential District (Screen 2,2) — Mildew Apartments, ground floor |
| **Appearance** | Stocky sprite (22x24). Housecoat covered in cat hair. Perpetual scowl. Massive ring of keys on belt. Hair in curlers, always. Carries a rent ledger and a baseball bat "for tenants who skip." Smells like damp wood and canned peaches. |
| **Role** | Shopkeeper (housing, supplies), Informant, Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (Apartments, Residential) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Her apartments serve as safe houses — pay rent (in canned food) to save/Heal. Knows every tenant's business — provides gossip and tips. Runs the "Eviction Notice" quest — collect overdue rent from bandit informants posing as tenants. If Charlie pays rent for a tenant, relationship with that tenant improves automatically. Her building has a hidden basement accessible through her apartment. Will sabotage landlord competitors if given enough canned goods. |

---

### Crowbar Ellis

> "Diver who found a fortune in the flooded subway and won't shut up about it."

| Field | Value |
|-------|-------|
| **One-Line** | Salvage expert plumbing the depths of drowned underground tunnels. |
| **Location** | Sewers (Screen 3,4) — Flooded tunnel entrance, near old subway station |
| **Appearance** | Lanky sprite (20x28). Diving suit modified with everyday clothes over it. Rust-colored stains from tunnel water. Goggles pushed up on forehead. Always carrying a crowbar, a flashlight, and a bag of "finds." Breath smells like rust. |
| **Role** | Shopkeeper (salvage, rare items), Quest Giver, Guide |
| **Presence** | Sewers, Overworld (surface entrance), Side-scrolling missions (Subway) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells rare items recovered from flooded subway cars — pre-war electronics, intact weapons, unopened supplies. Knows secret underwater passages accessible only by swimming. Quest: retrieve specific items from flooded areas — requires giving him a waterproof marker. His "finds" are randomized each visit. If Charlie helps him recover his lost diving partner, he provides a permanent 50% discount on salvage. His stories contain hints about hidden vault locations. |

---

### The Static Twins

> "Two radio operators who finish each other's sentences and broadcasts."

| Field | Value |
|-------|-------|
| **One-Line** | Siamese-talking broadcasters relaying messages across the wastes. |
| **Location** | Radio Tower (Screen 5,1) — Broadcast station, second floor |
| **Appearance** | Two matching sprites (18x24 each). Severely emaciated, almost ghostly. Headsets permanently fused to their skulls. Wear matching static-covered jumpsuits. Finish each other's sentences in conversation and in radio broadcasts. Have a single chair between them. Always speaking in near-unison. |
| **Role** | Informants (radio network), Quest Givers, Allies (combat support) |
| **Presence** | Overworld, Side-scrolling missions (anywhere with radio), Sewers |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Operate the city's only functional radio network — relay messages between factions. Their broadcasts provide mission alerts and world state updates. During combat, they can jam bandit communications (reduces enemy coordination). Quest: help them repair their transmitter — requires parts from three different districts. If both are happy with Charlie, they provide real-time enemy position updates. They know secrets about each faction and will share for a price. Their synchronized speech is eerie but effective. |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| The Hymnal Widow | Informant, Quest Giver | Cathedral (7,4) | Overworld, Cathedral | Overworld NPC | Lore, calming songs |
| Switchblade Theo | Shopkeeper, Quest Giver | School (6,2) | Overworld, Bandit fights | Overworld NPC | Knife trades |
| Pie King Roland | Shopkeeper, Antagonist | Docks (1,5) | Overworld, Docks missions | Overworld NPC | Food monopoly |
| Moss-Eyed Ruth | Guide, Shopkeeper | Swamp (8,1) | Overworld, Swamp, Sewers | Overworld NPC | Swamp navigation, medicine |
| The Broken Referee | Informant, Mediator | Town Square (4,3) | Overworld, Faction wars | Overworld NPC | Dispute resolution |
| Choirboy Rex | Quest Giver | Cathedral (7,3) | Overworld, Bandit fights | Overworld NPC | Father search quest |
| Sister Alloy | Shopkeeper, Ally | Cathedral (7,4) | Overworld, Cathedral | Overworld NPC | Food + cybernetics |
| Mildew Kate | Shopkeeper, Informant | Residential (2,2) | Overworld, Apartments | Overworld NPC | Safe houses, gossip |
| Crowbar Ellis | Shopkeeper, Guide | Sewers (3,4) | Sewers, Subway missions | Overworld NPC | Rare salvage |
| The Static Twins | Informants, Allies | Radio Tower (5,1) | Overworld, All missions | Overworld NPC | Radio network |

---

## Future Batches

This is Batch 7 of the NPC roster. Future batches will introduce:

- **Additional District NPCs** (each new map area gets 5-10 characters)
- **Bandit Faction Leaders** (tied to territorial control)
- **Traveling Merchants** (move between districts on schedules)
- **Hidden/Secret NPCs** (unlockable through specific actions)
- **Companion NPCs** (follow Charlie on overworld, join in combat)

Each batch will follow this format with consistent structure and cross-references to existing systems.