# NPCs — Batch 2

Design document for the second batch of 10 NPCs in Protection Racket. These characters expand the city's roster of shopkeepers, quest givers, allies, and ambient inhabitants.

**Note on Presence Context:** Every NPC in Protection Racket is classified into one of three presence contexts — **Overworld NPC**, **Side-Scroller Mission NPC**, or **One-Time Encounter NPC** — as defined in `game-overview.md` section 4. Each entry below carries a `Presence Context` row in its detail table and a matching column in the Quick Reference. This is independent of the older `Presence` row, which lists raw level types (Overworld, Sewers, Bandit Fights, Side-scrolling missions) for narrative reference only.

---

## NPC Entries

---

### Gutter Prince Milo

> "Child gang leader in a velvet choir robe."

| Field | Value |
|-------|-------|
| **One-Line** | Street-smart kid running a crew of orphaned pickpockets. |
| **Location** | Residential District (Screen 2,3) — Alley behind tenement buildings |
| **Appearance** | Small sprite (16x20). Oversized velvet choir robe with mismatched patches. Crown made from bent wire and bottle caps. Sneaks with calculated confidence. Carries a slingshot and stolen pocketknife. Muddy bare feet, impudent grin. |
| **Role** | Quest Giver, Informant, Potential Ally |
| **Presence** | Overworld, Bandit Fights (may help or hinder) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Runs a network of child pickpockets who gather intel. Will sell information about bandit patrol routes for small fees. His "crew" can steal items from other NPCs if relationship is high. Quest: retrieve his stolen "crown" from rival gang. If helped, his kids provide distraction abilities during infiltration missions — can create diversions to draw enemies away. |

---

### The Organ Grinder

> "Blind musician trading bullets for sheet music."

| Field | Value |
|-------|-------|
| **One-Line** | Elderly organ player who conducts deals in the underground market. |
| **Location** | Industrial Zone (Screen 8,3) — Abandoned theater basement |
| **Appearance** | Tall, frail sprite (20x32). Dark glasses over empty eye sockets (scars where eyes were). Worn formal attire, covered in dust. Portable organ strapped to back. Uses braille sheet music. Has a seeing-eye dog (actually a combat-ready mutant). |
| **Role** | Shopkeeper (ammunition, musical items), Quest Giver |
| **Presence** | Overworld, Sewers, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Trades in unusual currency — "sheet music" instead of cash. Players can trade bullets, scrap metal, or perform musical minigame for access to his stock. His "concert" items include sound-based weapons and enemy disruption tools. Can identify people by voice alone — provides identification services. Quest: retrieve a stolen antique organ from bandits. |

---

### Deputy Mire

> "Exhausted cop with mold growing in his lungs."

| Field | Value |
|-------|-------|
| **One-Line** | Burned-out lawman barely holding the district together. |
| **Location** | Town Square (Screen 4,2) — Dilapidated police precint entrance |
| **Appearance** | Medium sprite (22x24). Weathered face, perpetual cough. Mold-green stains on uniform from sewer exposures. Badge barely visible under grime. Carries an outdated revolver and a folder of unsolved cases. Moves slowly, breathing labored. |
| **Role** | Quest Giver, Informant, Backup (limited) |
| **Presence** | Overworld, Bandit Fights (may arrive late as backup) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Provides "wanted" quests — bandit bounties with varying rewards. His information is accurate but comes with depressing commentary. Limited combat ability due to health — can provide suppression fire but will retreat if too damaged. His "mold immunity" allows him to navigate sewer areas without taking damage. Quest: solve the mystery of his missing partner. |

---

### Sugar-Finger Rae

> "Pie addict who can identify flower strains by smell."

| Field | Value |
|-------|-------|
| **One-Line** | Sensory expert with an insatiable pie addiction. |
| **Location** | Graveyard District (Screen 3,2) — Near Old Bloom Pike's plots |
| **Appearance** | Stocky sprite (22x24). Permanently flour-dusted fingers (sugar residue). Perpetual crumbs on clothing. Eyes half-closed in contentment. Carries a pie in one hand constantly. Wears an apron with dozens of pocket for ingredients. Has an uncanny ability to sniff out rare flowers. |
| **Role** | Shopkeeper (consumables, crafting), Informant |
| **Presence** | Overworld, Sewers (trading posts) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Can identify flower strains and their effects by smell alone — acts as a "appraiser" for botanical items. Sells pie-based consumables with unique effects. Her "sugar rush" items provide temporary speed and accuracy buffs. Trades in pies as currency with certain NPCs. Quest: locate the legendary "Midnight Petal" pie recipe. |

---

### The Chapel Twins

> "Silent siblings armed with matching pistols."

| Field | Value |
|-------|-------|
| **One-Line** | Mute duo who communicate through gesture and gunfire. |
| **Location** | Cathedral District (Screen 7,5) — Ruined chapel exterior |
| **Appearance** | Two identical medium sprites (18x24 each). Shared choir robes, dusty and worn. Never speak — communicate via hand signals. Each carries a matched set of dual pistols. Synchronized movements, mirrored expressions. One has a scar across throat (explains silence). |
| **Role** | Ally (combat pair), Quest Givers |
| **Presence** | Overworld, Side-scrolling missions, Bandit Fights |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Fight in perfect tandem — their "crossfire" ability pins enemies between them. They only respond to players who respect their silence (don't try to make them speak). As a pair, they provide covering fire during retreats. Quest: find the person who cut out their voices. Can be recruited as permanent combat allies once their quest is complete. |

---

### Coach Ironwell

> "Gym teacher training kids in knife defense."

| Field | Value |
|-------|-------|
| **One-Line** | Military veteran teaching survival combat to street children. |
| **Location** | School District (Screen 6,3) — Abandoned gymnasium |
| **Appearance** | Large, imposing sprite (26x32). Coach's whistle perpetually around neck. Military haircut, scar across jaw. Gym clothes with padding worn as armor. Demonstrates knife techniques even when not teaching. Carries training wooden knives and one real blade (hidden). |
| **Role** | Quest Giver, Combat Trainer, Ally |
| **Presence** | Overworld, Side-scrolling missions (school defense) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Offers combat training — teaches Charlie new knife techniques and counters. Runs the "survival training" questline for local kids. His students can provide distractions or be rescued during bandit attacks. If school is defended successfully, he unlocks "knife throwing" as a player ability. Quest: retrieve his military service medal from bandit headquarters. |

---

### Miss Petalgrave

> "Botanist obsessed with preserving extinct flowers."

| Field | Value |
|-------|-------|
| **One-Line** | Scientist racing to save the last seeds of a poisoned world. |
| **Location** | Industrial Zone (Screen 8,1) — Greenhouse laboratory in refinery shadow |
| **Appearance** | Tall, thin sprite (20x30). Lab coat ruined by acid and radiation. Goggles permanently fogged. Plants growing from her hair and clothing. Carries seed packets in every pocket. Talks to her specimens. Hands shake from radiation exposure. |
| **Role** | Shopkeeper (botanical items, seeds), Quest Giver, Research |
| **Presence** | Overworld, Sewers (hidden labs), Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells rare botanical items and seeds for player-gardening system. Her "extinction prevention" quests involve retrieving seeds from dangerous areas. Provides radiation resistance items and antidotes. Her plants can be planted in safe zones to provide ongoing benefits. Quest: restore the "Garden of Last Hope" in the cemetery. |

---

### Rook the Lamplighter

> "Maintains flickering streetlights with stolen power cells."

| Field | Value |
|-------|-------|
| **One-Line** | Underground electrician keeping the city from total darkness. |
| **Location** | Residential District (Screen 2,4) — Rooftop watchpoint |
| **Appearance** | Wiry sprite (18x26). Tool belt heavy with stolen parts. Face perpetually lit by flickering bulb he's fixing. Carries a long pole with a grabber/clamp. Wears a coat made from electrical wire insulation. Glowing sparks follow him like fireflies. |
| **Role** | Shopkeeper (utility items), Informant, Quest Giver |
| **Presence** | Overworld (rooftops), Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Maintains the only safe rooftop passages — provides access to elevated routes. His "light maintenance" tasks keep certain areas illuminated (safe from certain enemies). Trades in power cells and electrical components. Provides intel on bandit movement through power grid monitoring. Quest: restore power to a specific district. His work reduces enemy spawns in lit areas. |

---

### Brother Flint

> "Choir conductor carrying military-grade ear protection."

| Field | Value |
|-------|-------|
| **One-Line** | Paranoid music director protecting his hearing and his choir. |
| **Location** | Cathedral District (Screen 7,4) — Inside St. Brassus, choir area |
| **Appearance** | Medium sprite (22x26). Formally dressed conductor, but visibly anxious. Massive ear protection headphones over clerical collar. White-knuckled grip on baton. Has a visible tremor from noise sensitivity. Carries a gun hidden inside his music stand. |
| **Role** | Quest Giver, Shopkeeper (rare items) |
| **Presence** | Overworld, Side-scrolling missions (Cathedral defense) |
| **Presence Context** | Side-Scroller Mission NPC |
| **Unique Behaviors** | His ear protection makes him immune to sonic attacks. Runs quests related to the choir's safety. His "protection" services can upgrade player's noise resistance. Has connections to Father Morrow and Little Saint Kev — will coordinate if both are involved in quests. Quest: find who keeps sabotaging the organ. Sells rare "silence" items that reduce enemy detection. |

---

### Cicada Tom

> "Wasteland scavenger wearing a coat of insect shells."

| Field | Value |
|-------|-------|
| **One-Line** | Survivor covered in the armor of the wastes. |
| **Location** | Black Market Docks (Screen 1,6) — Scrap yard entrance |
| **Appearance** | Medium sprite (20x28). Entire body covered in layered insect shells — creates clacking, rustling sounds when moving. Face barely visible between shell plates. Moves in jerky, insect-like patterns. Carries multiple scavenged weapons. Collects specimens in glass jars. |
| **Role** | Shopkeeper (rare salvage), Quest Giver, Informant |
| **Presence** | Overworld, Sewers, Bandit Fights (as scavenger) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells unique items recovered from the wasteland — rare weapons and tech unavailable elsewhere. His shell armor provides natural protection (reduced damage from certain enemies). Knows locations of hidden supply stashes. His "specimen collection" quests require catching specific insects for scientific rewards. Will trade information about bandit supply lines for food (pie-based currency preferred). |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| Gutter Prince Milo | Quest Giver, Informant | Residential (2,3) | Overworld, Bandit fights | Overworld NPC | Child crew intel network |
| The Organ Grinder | Shopkeeper, Quest Giver | Industrial (8,3) | Overworld, Sewers | Overworld NPC | Music-based trades |
| Deputy Mire | Quest Giver, Informant | Town Square (4,2) | Overworld, Bandit fights | Overworld NPC | Bounty quests, partner mystery |
| Sugar-Finger Rae | Shopkeeper, Informant | Graveyard (3,2) | Overworld, Sewers | Overworld NPC | Pie consumables, flower appraisal |
| The Chapel Twins | Ally, Quest Givers | Cathedral (7,5) | Overworld, Missions | Overworld NPC | Paired combat support |
| Coach Ironwell | Trainer, Quest Giver | School (6,3) | Overworld, School missions | Overworld NPC | Knife techniques, survival training |
| Miss Petalgrave | Shopkeeper, Quest Giver | Industrial (8,1) | Overworld, Sewers | Overworld NPC | Botanical items, seed restoration |
| Rook the Lamplighter | Shopkeeper, Informant | Residential (2,4) | Overworld, Rooftops | Overworld NPC | Rooftop access, power restoration |
| Brother Flint | Quest Giver, Shopkeeper | Cathedral (7,4) | Overworld, Cathedral | Side-Scroller Mission NPC | Choir protection, silence items |
| Cicada Tom | Shopkeeper, Informant | Docks (1,6) | Overworld, Sewers | Overworld NPC | Rare salvage, wasteland intel |

---

## Connections to Batch 1

These NPCs create cross-connections with Batch 1 characters:

- **Brother Flint** coordinates with **Father Morrow** and **Little Saint Kev** on cathedral operations
- **Coach Ironwell** works alongside **Miss Lattice** on school protection
- **Deputy Mire** is a colleague of **Marshal Gentry** — different districts, same badge
- **Sugar-Finger Rae** and **Old Bloom Pike** share botanical expertise
- **Miss Petalgrave** and **Old Bloom Pike** collaborate on seed preservation
- **Cicada Tom** supplies the **Crumb Butcher** with exotic ingredients
- **Rook the Lamplighter** maintains lights in areas near **Candlemouth Joan**

---

## Future Batches

Batch 3 will introduce:

- Bandit faction leaders
- Sewer colony NPCs
- Vehicle-based NPCs (including the Cadillac connection)
- The Woman (story-critical, Central Park)
- Additional quest hub characters