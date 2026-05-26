# NPCs — Batch 6

Design document for the sixth batch of 10 NPCs in Protection Racket. These characters expand the cathedral district's underground network, introduce black-market traders operating from unconventional professions, and explore child survivors who have adapted to violence through religious discipline, theft, and street-level commerce.

**Note on Presence Context:** Every NPC in Protection Racket is classified into one of three presence contexts — **Overworld NPC**, **Side-Scroller Mission NPC**, or **One-Time Encounter NPC** — as defined in `game-overview.md` section 4. Each entry below carries a `Presence Context` row in its detail table and a matching column in the Quick Reference. This is independent of the older `Presence` row, which lists raw level types for narrative reference only.

---

## NPC Entries

---

### Nettle Finn

> "Selling 'comfort tea' to hurt people — she's too young to know it's painkillers."

| Field | Value |
|-------|-------|
| **One-Line** | Child herbalist dispensing painkiller teas from a flower cart. |
| **Location** | Cathedral District (Screen 7,3) — Alley near St. Brassus rear entrance |
| **Appearance** | Tiny sprite (12x16). Dirt-smudged face, huge curious eyes. Wears a hand-me-down dress patched with flower symbols. Carries a wooden cart stacked with labeled jars and dried herbs. Move slowly, carefully — like a miniature apothecary. Has a perpetual look of serious concentration. Her cart has wheels made from old toys. |
| **Role** | Shopkeeper (consumables, healing), Quest Giver |
| **Presence** | Overworld, Side-scrolling missions (Cathedral, alleyways) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells "comfort teas" — technically legal herbal remedies that happen to contain painkiller properties. Her teas provide healing over time, pain resistance, and calm effects. Doesn't fully understand what she sells — thinks it's just "make-feel-better tea." Runs "herb gathering quests" — children fetch ingredients from dangerous areas. Her prices are cheap because she doesn't understand value. Can teach Charlie "herbalist knowledge" — identify plants. Quest: protect her cart during a raid. Her innocence makes her unassuming — perfect cover for larger operations. |

---

### Smokehouse Earl

> "Barbecue pitmaster whose smoke hides illegal ammo manufacturing."

| Field | Value |
|-------|-------|
| **One-Line** | Pitmaster cooking up both brisket and black-market ammunition. |
| **Location** | Industrial Zone (Screen 8,3) — Smokehouse behind the old slaughterhouse |
| **Appearance** | Massive sprite (28x32). Permanent grease and smoke stains on everything. Enormous leather apron with heat damage. Massive smoker rig that doubles as ammo press. Face permanently red from heat. Speaks in slow, smoky drawl. Has a collection of custom-built cooking tools that are also weapons. Smells like oak and cordite. His "restaurant" is hidden behind false smoke stacks. |
| **Role** | Shopkeeper (ammo, weapons), Quest Giver, Informant |
| **Presence** | Overworld, Side-scrolling missions, Sewers (hidden market) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Creates ammunition in his smoker — the smoke hides the press operation. Sells specialty rounds: "brisket bullets" (explosive), "rib bones" (armor-piercing), "sauce shells" (acid). His barbecue is legendary — free with ammo purchases. Runs "ingredient quests" — find rare woods and spices for his smoker. Knows every illegal shipment through the docks — information broker. His smoker produces enough smoke to hide escape routes. Quest: help him defend his operation from raiders. His food is payment enough for many. |

---

### Bell Choir Annie

> "Choirgirl with throwing knives hidden in her sleeves — perfect pitch, perfect aim."

| Field | Value |
|-------|-------|
| **One-Line** | Devout choir member with a deadly hidden arsenal in her robes. |
| **Location** | Cathedral District (Screen 7,4) — St. Brassus choir loft |
| **Appearance** | Graceful sprite (16x24). Pristine white choir robes with silver trim. Perpetually serene expression. Long sleeves that drape past her hands — hiding her arsenal. Moves with dancer-like precision. Carries a hymnal that doubles as a knife roll. Has never been seen without her choir headdress. Speaks in perfect, melodic tones. Her sleeves move when she sings — the perfect release mechanism. |
| **Role** | Ally (combat), Quest Giver, Informant |
| **Presence** | Overworld, Cathedral missions, Side-scrolling (stealth) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Throws knives with musical precision — each blade "sings" as it flies. Her knives are hidden in her sleeves — disarming appearance. Runs "solo performance" quests — eliminate targets silently. Can provide cover fire during Cathedral missions. Her "songs" are actually combat signals to other choir members. Knows every entrance to the cathedral — secret passages. Never misses practice or a kill. Quest: discover her "solo" — the one target she was trained to eliminate. Her choir training is actually assassin discipline. |

---

### Dockyard Moses

> "Ferryman transporting refugees through toxic canals in a rusted boat."

| Field | Value |
|-------|-------|
| **One-Line** | Boat captain navigating poison waterways to safer territories. |
| **Location** | Black Market Docks (Screen 1,5) — Canal entrance near the toxic marsh |
| **Appearance** | Weathered sprite (22x28). Old rain jacket covered in waterproof patches. Worn pilot's cap, permanent squint from toxic glare. His boat is a rusted workboat with a patched canopy. Carries a long pole and an old radio. Speaks in low, gravelly tones — shouting over engines. Has a network of hidden waterways memorized. His hands are permanently stained from the canal water. |
| **Role** | Quest Giver, Transport (refugee routes), Informant |
| **Presence** | Overworld, Canal missions, Side-scrolling (boat sequences) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Transports refugees through toxic canals — dangerous but necessary routes. His "ferry" quests involve escort missions through contaminated waters. Knows every safe passage through the marsh — hidden routes. His boat has been modified with filtration systems. Runs "rescue quests" — retrieve trapped refugees from flooded areas. His radio picks up strange transmissions from downriver. Can provide passage to otherwise inaccessible areas. Quest: help him find his lost daughter — taken by a bandit gang. The canals remember everything — he finds bodies, not people. |

---

### Miss Thimble

> "Elder seamstress mending bulletproof choir robes in a cramped attic."

| Field | Value |
|-------|-------|
| **One-Line** | Aged tailor repairing protective garments for the cathedral's child soldiers. |
| **Location** | Cathedral District (Screen 7,4) — Attic above St. Brassus |
| **Appearance** | Tiny, hunched sprite (14x20). Thick glasses magnifying kind eyes. Always surrounded by fabric, thread, and needles. Wears a thimble on every finger — hence her name. Carries a specialized sewing kit with embedded armor patches. Hands move with incredible speed despite her age. Her attic workspace is cluttered with half-finished robes. Speaks in gentle murmurs — motherly and warm. Has patched every choir robe for decades. |
| **Role** | Shopkeeper (armor, repairs), Quest Giver, Informant |
| **Presence** | Overworld, Cathedral missions, Side-scrolling (behind lines) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Repairs and creates bulletproof choir robes — each one custom-fitted. Her "reinforced stitch" provides +2 armor to any garment. Runs "material quests" — find rare fabrics and threads. Knows every choir member's measurements — intelligence network. Her attic has secret windows overlooking the cathedral. Can upgrade Charlie's armor if given materials. Remembers every child she's dressed — their sizes, wounds, growth. Quest: find her lost needle case — taken by The Cradle Rat. Her needles are also weapons — sharpened for defense. |

---

### Tarnished Lou

> "Scrap collector whose magnetized prosthetic arm hauls heavier loads than anyone."

| Field | Value |
|-------|-------|
| **One-Line** | One-armed salvage operator with a powerful electromagnetic limb. |
| **Location** | Industrial Zone (Screen 8,2) — Scrap yard perimeter |
| **Appearance** | Stocky sprite (22x26). Wears a patchwork coat full of metal fragments. His left arm is a visible prosthetic — crude but functional, with visible copper coils. The arm hums faintly when activated. Carries a massive hook and a collection bag. Face marked with old scars — industrial accidents. Speaks in short, gruff sentences. His magnet can be heard activating from across the yard. Has salvaged everything useful from the zone. |
| **Role** | Shopkeeper (salvage, metal), Quest Giver, Ally (combat) |
| **Presence** | Overworld, Scrap yards, Bandit Fights (opportunist) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | His prosthetic arm has an electromagnetic field — attracts weapons, scrap, and enemies. Sells rare metals and salvage — vehicle upgrades, crafting. Runs "scavenger quests" — find specific components in rubble. His magnet can disarm armed enemies — yank weapons from their hands. Knows every scrap pile in the industrial zone. His arm can be overloaded — creates magnetic pulses that stun nearby enemies. Quest: find the original plans for his prosthetic. His salvage network spans the entire city. |

---

### Brother Vale

> "Monk training orphans in survival tactics disguised as religious exercises."

| Field | Value |
|-------|-------|
| **One-Line** | Hooded instructor teaching children to fight in the name of faith. |
| **Location** | Cathedral District (Screen 7,4) — Under-St. Brassus training basement |
| **Appearance** | Tall, imposing sprite (24x30). Simple brown robes with rope belts. Face hidden by deep hood shadow. Carries a wooden staff that's also a concealed blade. Moves with eerie, practiced silence. Speaks rarely — when he does, it's in measured, philosophical tones. His training basement is full of practice dummies and children. Has trained every child fighter in the cathedral. His hood never falls back — no one has seen his full face. |
| **Role** | Quest Giver, Trainer (skill upgrades), Ally (combat) |
| **Presence** | Overworld, Cathedral missions, Side-scrolling (training) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Trains children in combat under the guise of "spiritual discipline." Can teach Charlie new combat techniques — hidden skill trees. His "exercises" are actually lethal techniques. Runs "discipline quests" — complete training trials for rewards. His basement connects to secret tunnels throughout the district. Coordinates with Miss Thimble on equipment, Brother Coal on doctrine. Never raises his voice — his presence commands respect. Quest: prove yourself worthy of his "final lesson." His staff contains a hidden blade — religious icon turned weapon. |

---

### The Cradle Rat

> "Orphan thief living in the cathedral walls, stealing to survive."

| Field | Value |
|-------|-------|
| **One-Line** | Shadow-born pickpocket who knows every secret passage in the church. |
| **Location** | Cathedral District (Screen 7,4) — Inside St. Brassus walls |
| **Appearance** | Tiny sprite (12x16). Wild, unkempt hair, big desperate eyes. Wears patchwork clothes stolen from other children. Moves like a ghost — never makes sound. Has a collection of stolen items in a hidden cache. Carries a sharpened piece of church brass — his only weapon. Speaks in rapid whispers — afraid of being heard. His "home" is a hidden alcove inside the cathedral walls. Never stays in one place long. |
| **Role** | Quest Giver, Informant, Thief (steals from enemies) |
| **Presence** | Overworld (hidden), Cathedral walls, Bandit Fights (steals from casualties) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Lives inside the cathedral walls — knows every hidden passage. Can steal from enemies during combat — picks pockets while fighting. Runs "acquisition quests" — retrieve specific items for payment. Knows who visits the cathedral and when — intelligence. His thefts fund a small orphanage network. Can unlock sealed doors and chests. Quest: discover why he steals — his sister needs medicine. His "cradle" is a network of children across the city. |

---

### Mister Soot

> "Chimney cleaner who hasn't seen reality clearly since the refinery collapse."

| Field | Value |
|-------|-------|
| **One-Line** | Hallucinating sweeper who sees things in the smoke that aren't there. |
| **Location** | Industrial Zone (Screen 8,4) — Old apartment complex chimneys |
| **Appearance** | Gaunt sprite (20x26). Permanent soot coating — black from head to toe. Eyes have a permanent, unfocused quality. Carries chimney cleaning tools and a canvas bag of collected debris. Speaks to people who aren't there — or maybe they are. Has a collection of "treasures" found in chimneys — mostly garbage. Moves with strange, dreamlike purpose. His hallucinations might not be hallucinations at all. Smells permanently of smoke and something chemical. |
| **Role** | Quest Giver, Informant (unreliable), Supplier (unique items) |
| **Presence** | Overworld, Industrial missions, Night encounters |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | His "visions" from chimney smoke sometimes reveal hidden truths. Provides strange items found in chimneys — message fragments, secret codes. Runs "chimney quests" — clean specific chimneys for rewards. His hallucinations might be seeing other dimensions — or toxins. Knows what people hide in their chimneys — blackmail material. Can identify poison smoke vs. normal smoke. His "delusions" are sometimes terrifyingly accurate. Quest: find out what he saw in the refinery chimney that broke his mind. His brush reaches places others can't. |

---

### Goldtooth Mara

> "Black-market dentist trading golden fillings for bullets."

| Field | Value |
|-------|-------|
| **One-Line** | Questionable oral surgeon extracting payments in precious metal. |
| **Location** | Black Market Docks (Screen 1,5) — Hidden dental chair in a shipping container |
| **Appearance** | Unsettling sprite (20x28). Perpetual unsettling smile showing gold teeth. Wears a stained medical coat over street clothes. Carries a dentist's bag full of tools and "supplies." Has a chair that looks like it was stolen from a clinic. Speaks with a lisp caused by her gold teeth — some are fake. Her "clinic" is a converted shipping container with horrible lighting. Has extracted teeth from bandit bosses and mayors alike. |
| **Role** | Shopkeeper (ammo, unique goods), Quest Giver, Informant |
| **Presence** | Overworld (hidden), Sewers, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Accepts gold teeth as payment — she has a collection. Sells rare ammo made from extracted dental gold. Runs "extraction quests" — retrieve gold from targets. Knows everyone's secrets — they tell her while sedated. Her anesthesia is questionable — patients reveal more than intended. Can perform "special procedures" that provide permanent buffs. Her gold collection is currency in certain circles. Quest: help her recover her stolen dental tools. Her chair has hidden restraints — customers don't always leave voluntarily. |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| Nettle Finn | Shopkeeper, Quest Giver | Cathedral (7,3) | Overworld, Alleys | Overworld NPC | Healing teas |
| Smokehouse Earl | Shopkeeper, Quest Giver | Industrial (8,3) | Overworld, Sewers | Overworld NPC | Ammo crafting |
| Bell Choir Annie | Ally, Quest Giver | Cathedral (7,4) | Overworld, Missions | Overworld NPC | Combat, stealth |
| Dockyard Moses | Quest Giver, Transport | Docks (1,5) | Overworld, Canals | Overworld NPC | Refugee routes |
| Miss Thimble | Shopkeeper, Informant | Cathedral (7,4) | Overworld, Attic | Overworld NPC | Armor repairs |
| Tarnished Lou | Shopkeeper, Ally | Industrial (8,2) | Overworld, Fights | Overworld NPC | Salvage, combat |
| Brother Vale | Quest Giver, Trainer | Cathedral (7,4) | Overworld, Basement | Overworld NPC | Skill upgrades |
| The Cradle Rat | Quest Giver, Informant | Cathedral (7,4) | Overworld, Walls | Overworld NPC | Stealth, intel |
| Mister Soot | Quest Giver, Supplier | Industrial (8,4) | Overworld, Night | Overworld NPC | Visions, items |
| Goldtooth Mara | Shopkeeper, Quest Giver | Docks (1,5) | Overworld, Sewers | Overworld NPC | Ammo, intel |

---

## Connections to Previous Batches

These NPCs create cross-connections with previous batches:

- **Nettle Finn** sources herbs from **Old Bloom Pike's** grave gardens
- **Bell Choir Annie** trains alongside **Little Saint Kev** and **Benny the Bellringer**
- **Miss Thimble** repairs robes for all choir members — including **Choirboy Vincent**
- **Brother Vale** trained **Little Saint Kev** in his "screaming psalm" technique
- **The Cradle Rat** once stole from **Father Morrow** — now has an uneasy truce
- **Smokehouse Earl** supplies **The Crumb Butcher** with specialty ammunition
- **Dockyard Moses** was once **The Milk Runner's** navigation instructor
- **Tarnished Lou** salvages parts for **Rivet Jack's** vehicle upgrades
- **Goldtooth Mara** has extracted teeth from **Pastor Hume** — blackmail material
- **Mister Soot** was **Candlemouth Joan's** colleague before the refinery collapse

---

## Future Batches

Batch 7 will introduce:

- Bandit leadership and faction heads
- The Cadillac's original owner and backstory
- Sewer colony leadership and council
- The Woman (story-critical, Central Park appearances)
- Vehicle-based NPCs and mechanics
- Romantic option NPCs
- End-game quest givers
- The "Pie Council" full roster

---

## Notes

This batch introduces several new themes:

- **Child entrepreneurs** (Nettle Finn) operating in gray-market healthcare
- **Industrial black market** (Smokehouse Earl, Goldtooth Mara) using unusual covers
- **Religious militarization** (Bell Choir Annie, Brother Vale) as survival strategy
- **Underground transport** (Dockyard Moses) through dangerous territories
- **Prosthetic technology** (Tarnished Lou) as salvage culture innovation
- **Architectural infiltration** (The Cradle Rat) living within structures
- **Toxic exposure effects** (Mister Soot) as consequence of the environment
- **Dental economy** (Goldtooth Mara) as bizarre but functional trade system