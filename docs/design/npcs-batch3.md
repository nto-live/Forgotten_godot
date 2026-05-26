# NPCs — Batch 3

Design document for the third batch of 10 NPCs in Protection Racket. These characters introduce political corruption, frontier-style protection, cybernetics, and the darker civilian economy of the post-collapse city.

**Note on Presence Context:** Every NPC in Protection Racket is classified into one of three presence contexts — **Overworld NPC**, **Side-Scroller Mission NPC**, or **One-Time Encounter NPC** — as defined in `game-overview.md` section 4. Each entry below carries a `Presence Context` row in its detail table and a matching column in the Quick Reference. This is independent of the older `Presence` row, which lists raw level types (Overworld, Sewers, Bandit Fights, Side-scrolling missions) for narrative reference only.

---

## NPC Entries

---

### Mayor Candlewick

> "Corrupt politician promising 'safe pie futures.'"

| Field | Value |
|-------|-------|
| **One-Line** | Elected official running a protection racket disguised as civic duty. |
| **Location** | Town Square (Screen 4,3) — City Hall (upper floor, behind locked doors) |
| **Appearance** | Pudgy sprite (26x28). Expensive but ill-fitting suit, tie loosened. Greasy hair combed over bald spot. Perpetual oily smile. Desk covered in campaign flyers and pie-related bribes. Has a hidden safe behind the portrait of his predecessor. |
| **Role** | Quest Giver, Informant (deceptive), Shopkeeper (premium goods) |
| **Presence** | Overworld (locked until quest), Side-scrolling missions (mayor events) |
| **Presence Context** | Side-Scroller Mission NPC |
| **Unique Behaviors** | Trades in "pie futures" — promises of protection in exchange for pie tribute. His "safety" guarantees are actually protection scams. Provides quests related to silencing dissent and "eliminating" rival candidates. His shop sells premium items but at corrupt prices. Will betray Charlie if it serves his re-election. Quest: expose his pie futures fraud or join his conspiracy. |

---

### Rust-Eyed Clara

> "Teen mechanic with copper dust permanently in her eyes."

| Field | Value |
|-------|-------|
| **One-Line** | Child prodigy with cybernetic vision who sees through metal. |
| **Location** | Industrial Zone (Screen 8,2) — Scrap yard workshop |
| **Appearance** | Small sprite (16x22). Oversized mechanic's coveralls, stained with every metal hue. Eyes glow copper-orange from permanent dust and cybernetic implants. Carries welding torch like a pen. Has built prosthetic limbs for half the district. Fingers perpetually burned but incredibly precise. |
| **Role** | Shopkeeper (weapon repairs, upgrades), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (vehicle repair), Sewers |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Can repair and upgrade weapons using scrap. Her copper-dust vision lets her spot hidden mechanisms and traps. Runs a "build your own" questline — gather parts to construct a custom weapon. Her workshop is a safe zone in the industrial district. May ask Charlie to retrieve stolen tools from bandits. Her prices improve if given rare metals. |

---

### The Mourning Baker

> "Sings funeral hymns while making hand pies."

| Field | Value |
|-------|-------|
| **One-Line** | Grief-stricken pastry chef turning mourning into commerce. |
| **Location** | Graveyard District (Screen 3,1) — Cart near fresh graves |
| **Appearance** | Medium sprite (20x26). Black baking apron over mourning clothes. Perpetually red eyes from weeping. Sings hymns in a beautiful, haunting voice while kneading dough. Makes hand pies shaped like coffins and tombstones. Has ash in her hair from funeral pyres. |
| **Role** | Shopkeeper (consumables), Quest Giver, Informant |
| **Presence** | Overworld, Sewers (delivery), Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "funeral pies" — consumables that provide temporary death resistance and health regeneration. Her hymns can be heard across the graveyard — serve as a warning system for danger. Knows burial secrets and who owes whom money in the district. Her pies use grave soil (explicit). Quest: retrieve her husband's wedding ring from bandits. Her grief-powered voice can stun enemies in range. |

---

### Nailbat Harvey

> "Local drunk who protects the bus stop from raiders."

| Field | Value |
|-------|-------|
| **One-Line** | Alcohol-fueled guardian of the last public transit. |
| **Location** | Residential District (Screen 2,5) — Abandoned bus stop shelter |
| **Appearance** | Large, rumpled sprite (24x28). Perpetually stained shirt and pants. Wild white beard, rosy nose. Carries a nailbat — baseball bat studded with nails. Empty bottles clink in his coat pockets. Staggering stance but surprising reflexes. Keeps a vigil every night. |
| **Role** | Ally (combat), Quest Giver, Informant |
| **Presence** | Overworld, Bandit Fights (defense), Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Acts as guardian of the bus stop — will fight any raiders who approach. His "last bus" quest involves protecting the stop during wave attacks. Knows the schedules of all bandit movements in the area. His nailbat deals devastating damage but his aim is wild. May give Charlie "hangover potions" that provide temporary strength at the cost of accuracy. Quest: find the legendary "Last Route" bus he claims still runs. |

---

### Daisy Chain Rick

> "Sells counterfeit flower seeds in alleyways."

| Field | Value |
|-------|-------|
| **One-Line** | Con artist growing fake hope in plastic-looking plots. |
| **Location** | Black Market Docks (Screen 1,4) — Alleyway near condemned buildings |
| **Appearance** | Wiry sprite (18x24). Patchwork jacket covered in seed pockets. Perpetual salesman grin showing gold teeth. Carries a wagon of "special" seeds that never quite grow right. Has a flower tattoo on his neck that moves when he lies. Winks constantly. |
| **Role** | Shopkeeper (botanical items), Quest Giver, Informant |
| **Presence** | Overworld, Sewers (underground sales) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells counterfeit seeds that sprout into disappointing plants. However, some "duds" mutate into rare strains — randomized loot. His information network is second only to Gutter Prince Milo. Runs a "seed scam" quest — either help him sell fake seeds or expose him. His "genuine article" seeds are actually worth having. Will trade information for pie. His flowers can be used as truth serums (questionable effectiveness). |

---

### Sister Mercy-9

> "Half-cybernetic medic nun."

| Field | Value |
|-------|-------|
| **One-Line** | Augmented healer who blends faith with machine. |
| **Location** | Cathedral District (Screen 7,4) — Side chapel of St. Brassus |
| **Appearance** | Medium sprite (20x26). Traditional nun habit with visible cybernetic modifications. One arm is fully mechanical (gleaming steel, medical tools integrated). One eye glows soft blue. Carries a medic bag and a small pistol "blessed by the machine god." Speaks in calm, measured tones. |
| **Role** | Shopkeeper (medicine, healing items), Ally (combat medic), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions, Bandit Fights |
| **Presence Context** | Side-Scroller Mission NPC |
| **Unique Behaviors** | Provides healing items and can restore player health in combat. Her cybernetic arm can perform field surgeries. Runs the "mechanical salvation" questline — retrieve cybernetics for the poor. Her "blessed bullets" combine medicine and violence. If relationship is high, she'll revive Charlie once per encounter. Her faith and technology conflict is ongoing. Quest: retrieve stolen medical supplies from bandits. |

---

### The Choir Marshal

> "Armed escort leading schoolchildren through sniper zones."

| Field | Value |
|-------|-------|
| **One-Line** | Battle-hardened guardian ferrying kids through death corridors. |
| **Location** | School District (Screen 6,1) — Crossing point between school and safe zone |
| **Appearance** | Large, scarred sprite (26x30). Body armor worn over civilian clothes. Carries a scoped rifle and a sidearm. Face hardened, eyes constantly scanning for threats. Has a child-like drawing in his breast pocket. Moves with military precision but gentle hands. |
| **Role** | Ally (combat escort), Quest Giver, Informant |
| **Presence** | Overworld, Side-scrolling missions (escort quests), Bandit Fights |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Runs "safe passage" quests — escort children through sniper zones to safety. His rifle can provide overwatch fire. Knows all the safe routes through the city. Works with Miss Lattice to coordinate school evacuations. His "escort mission" involves surviving waves of enemies while protecting NPC children. Will sacrifice himself if necessary. Quest: find the "last safe route" his brother died mapping. |

---

### Bluecoat Eddie

> "Teen delinquent with a stolen police uniform."

| Field | Value |
|-------|-------|
| **One-Line** | Wannabe cop playing authority with stolen badges. |
| **Location** | Town Square (Screen 4,4) — Streets near the police station |
| **Appearance** | Skinny teen sprite (18x24). Oversized police uniform, badge barely clinging. Carries a toy-like baton and cap gun (that shoots real bullets). Attempts authoritative stance but legs wobble. Has a "police scanner" that only receives static. |
| **Role** | Quest Giver (reformed), Potential Ally, Informant |
| **Presence** | Overworld, Bandit Fights (interferes), Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | His "arrests" cause chaos — he'll try to detain enemies, often failing hilariously. Quest: either turn him in to Deputy Mire or mentor him. If mentored, becomes a useful informant who can access places real cops can't. His stolen uniform occasionally grants him false authority. His scanner is broken but he doesn't know it — provides random "tips." Will switch sides if his delusion is shattered. |
| **Note** | This character can follow either an anti-hero redemption arc or a cautionary tale depending on player choices. |

---

### Fevermouth Jill

> "Smuggler coughing flower spores into a rag."

| Field | Value |
|-------|-------|
| **One-Line** | Contagious courier with a botanical payload. |
| **Location** | Black Market Docks (Screen 1,5) — Hidden cargo hold |
| **Appearance** | Frail sprite (18x26). Permanently hunched from coughing. Face covered by a cloth mask soaked in flower pollen. Carries hidden cargo in hollowed-out pies. Has a perpetual feverish glow. Fingers stained from handling spores. Speaks in rasps between coughs. |
| **Role** | Shopkeeper (rare botanical items), Quest Giver, Smuggler |
| **Presence** | Overworld, Sewers, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Her cough spreads flower spores that can confuse enemies or provide buffs. Runs smuggling quests — deliver hidden cargo for profit. Her "fever flowers" cause hallucinations in enemies. Her health is fragile — may die if not protected. Her cargo is highly valuable to bandits and traders alike. Quest: retrieve her "special shipment" from intercepted supplies. Her cough is contagious — proximity to others spreads minor debuffs. |

---

### Patchwork Minnie

> "Tailor repairing uniforms with funeral cloth."

| Field | Value |
|-------|-------|
| **One-Line** | Seamstress weaving mourning into protection. |
| **Location** | Graveyard District (Screen 3,2) — Tiny shop in funeral district |
| **Appearance** | Small sprite (16x22). Perpetually sewing — needles always in hand. Dress made from stitched-together funeral clothes. Carries a seam ripper that doubles as a weapon. Has buttons and thread in her hair. Eyes constantly red from working by candlelight. |
| **Role** | Shopkeeper (armor upgrades), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Repairs and upgrades armor using funeral cloth — provides resistance to death effects. Her "mourning armor" sets provide unique bonuses. Runs the "last stitching" questline — repair special uniforms for survivors. Her shop is a safe haven in the graveyard. She knows who died recently and where they're buried. Her needles can be used as weapons (silent, deadly). Quest: retrieve her stolen sewing machine from bandits. |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| Mayor Candlewick | Quest Giver, Shopkeeper | Town Square (4,3) | Overworld, Missions | Side-Scroller Mission NPC | Political corruption, premium goods |
| Rust-Eyed Clara | Shopkeeper, Quest Giver | Industrial (8,2) | Overworld, Sewers | Overworld NPC | Weapon repairs, cybernetic vision |
| The Mourning Baker | Shopkeeper, Informant | Graveyard (3,1) | Overworld, Sewers | Overworld NPC | Funeral pies, death resistance |
| Nailbat Harvey | Ally, Quest Giver | Residential (2,5) | Overworld, Bandit fights | Overworld NPC | Bus stop guardian, combat |
| Daisy Chain Rick | Shopkeeper, Informant | Docks (1,4) | Overworld, Sewers | Overworld NPC | Seed scams, intel network |
| Sister Mercy-9 | Shopkeeper, Ally | Cathedral (7,4) | Overworld, Missions | Side-Scroller Mission NPC | Healing, combat medic |
| The Choir Marshal | Ally, Quest Giver | School (6,1) | Overworld, Escort missions | Overworld NPC | Safe passage, school defense |
| Bluecoat Eddie | Quest Giver, Informant | Town Square (4,4) | Overworld, Bandit fights | Overworld NPC | Delinquent redemption arc |
| Fevermouth Jill | Shopkeeper, Smuggler | Docks (1,5) | Overworld, Sewers | Overworld NPC | Spore weapons, smuggling |
| Patchwork Minnie | Shopkeeper, Quest Giver | Graveyard (3,2) | Overworld, Missions | Overworld NPC | Armor upgrades, funeral cloth |

---

## Connections to Previous Batches

These NPCs create cross-connections with Batch 1 and Batch 2 characters:

- **Sister Mercy-9** works alongside **Father Morrow** and **Mother Static** on cathedral medical needs
- **The Choir Marshal** coordinates with **Miss Lattice** and **Coach Ironwell** on school safety
- **Mayor Candlewick** is a political rival of **Marshal Gentry** — they pretend not to know each other
- **Patchwork Minnie** sources cloth from **The Mourning Baker** — funeral-to-fabric pipeline
- **Rust-Eyed Clara** supplies repairs to **Rook the Lamplighter** and **Cicada Tom**
- **Nailbat Harvey** was a former colleague of **Deputy Mire** before both burned out
- **Fevermouth Jill** sources seeds from **Daisy Chain Rick** and **Old Bloom Pike**
- **Bluecoat Eddie** idolizes **Marshal Gentry** but is too afraid to approach him
- **Daisy Chain Rick** has tensions with **Gutter Prince Milo** over territory

---

## Future Batches

Batch 4 will introduce:

- Bandit faction leaders and lieutenants
- The Cadillac's previous owners and connections
- Sewer colony leadership
- The Woman (story-critical, Central Park)
- Vehicle-based NPCs and mechanics
-romantic option NPCs
- End-game quest givers

---

## Notes

This batch introduces several new themes:

- **Political corruption** (Mayor Candlewick) as a faction beyond bandits
- **Cybernetic augmentation** (Sister Mercy-9, Rust-Eyed Clara) expanding the tech tree
- **Escort mechanics** (The Choir Marshal) as a new mission type
- **Disease/contagion** (Fevermouth Jill) as a status effect system
- **Redemption arcs** (Bluecoat Eddie) for morally complex choices