# NPCs — Batch 5

Design document for the fifth batch of 10 NPCs in Protection Racket. These characters expand the school district, introduce substance-trade mechanics, explore the intersection of faith and commerce, and deepen the post-collapse youth culture through street games, scavenging, and survival economies.

**Note on Presence Context:** Every NPC in Protection Racket is classified into one of three presence contexts — **Overworld NPC**, **Side-Scroller Mission NPC**, or **One-Time Encounter NPC** — as defined in `game-overview.md` section 4. Each entry below carries a `Presence Context` row in its detail table and a matching column in the Quick Reference. This is independent of the older `Presence` row, which lists raw level types (Overworld, Sewers, Bandit Fights, Side-scrolling missions) for narrative reference only.

---

## NPC Entries

---

### The Milk Runner

> "Courier delivering powdered milk through gang territory."

| Field | Value |
|-------|-------|
| **One-Line** | Essential supply runner braving hostile streets for baby formula. |
| **Location** | Residential District (Screen 3,2) — Roams between zones |
| **Appearance** | Agile sprite (18x24). Mud-covered courier jacket with "MILK" painted on back in faded letters. Worn sneakers, dark circles under eyes from constant movement. Carries a heavy backpack and always scans for threats. Has a bandolero of formula cans across his chest. Moves with nervous energy. |
| **Role** | Quest Giver, Informant, Supplier (essential goods) |
| **Presence** | Overworld (roaming), Supply missions, Bandit Fights |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Delivers powdered milk and baby formula across hostile territory — essential for survival. Runs "milk route" quests — escort deliveries through gang-controlled streets. Knows all the back ways through the city — faster routes if dangerous. His routes change daily to avoid bandits. Provides warnings about road closures and ambushes. Trade goods are valuable to multiple factions. Quest: retrieve his stolen delivery bike. His reliability is his reputation — never misses a delivery. |

---

### Sable June

> "Tattoo artist using flower dye ink."

| Field | Value |
|-------|-------|
| **One-Line** | Underground ink craftsman marking clients with botanical pigments. |
| **Location** | School District (Screen 6,3) — Back alley tattoo parlor |
| **Appearance** | Sleek sprite (20x26). Dyed black hair, silver rings on every finger. Wears a leather apron over paint-stained clothes. Hands permanently colored from ink work. Carries tattoo machine and ink bottles. Has a collection of custom needles. Speaks softly — her work requires precision. Her parlor is hidden behind a laundromat. |
| **Role** | Shopkeeper (tattoos with effects), Quest Giver, Informant |
| **Presence** | Overworld, Side-scrolling missions, Sewers (client visits) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Creates tattoos with special properties — "shield marks" for extra HP, "speed lines" for movement boost, "flower blooms" that release healing pollen. Her flower-based inks come from Old Bloom Pike's gardens. Runs "commission quests" — retrieve rare ink ingredients. Knows which gang members have which tattoos — identification. Her parlor is neutral ground — no fighting allowed. Can identify people by their tattoos. Quest: create the legendary "full body" tattoo for a client. Her work is painful but permanent. |

---

### The Marble Kid

> "Street gambler hustling armed children after school."

| Field | Value |
|-------|-------|
| **One-Line** | Pre-teen grifter running illegal games in the schoolyard. |
| **Location** | School District (Screen 6,2) — School playground (after hours) |
| **Appearance** | Small, wiry sprite (14x18). Oversized cap, constantly adjusting it. Quick hands that never stop moving. Wears a too-big coat full of hidden pockets. Carries a bag of marbles and a loaded slingshot. Eyes always calculating. Has a collection of "won" items frommarketees. Never plays fair — but never cheats openly. |
| **Role** | Quest Giver, Informant, Gambler (minigame) |
| **Presence** | Overworld, School District, Bandit Fights (flees) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Runs illegal marble games — bet items, win big or lose everything. His "special marbles" have hidden properties. Runs "collection quests" — find rare marbles for his set. Knows what every kid in the school district carries — information network. His games are a cover for intelligence gathering. Can teach Charlie "street gambit" — trading bonuses in dialogue. Never reveals his real name. Quest: beat him at his own game to earn respect. His marbles are actually stolen from wealthier kids. |

---

### Whisper Anne

> "Librarian preserving banned recipe books."

| Field | Value |
|-------|-------|
| **One-Line** | Quiet archivist hiding culinary knowledge from the authorities. |
| **Location** | School District (Screen 6,4) — Hidden library basement |
| **Appearance** | Gentle sprite (18x26). Plain clothes, hair in a practical bun. Glasses perpetually sliding down her nose. Carries books everywhere — stacks she reads while walking. Has a cart of "banned" cookbooks. Speaks in whispers — hence her name. Her basement is packed with shelves. Has a small reading lamp that's always on. |
| **Role** | Shopkeeper (recipes), Quest Giver, Informant |
| **Presence** | Overworld (hidden), Sewers, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells recipe books with special dish effects — "healing stews," "speed coffee," "bravery brews." Her recipes use foraged ingredients — survival cooking. Runs "book rescue quests" — recover lost or burned cookbooks. Knows the history of the city's food culture. Her library is hidden — must be invited. Can teach Charlie cooking for buffs. Recipes unlock at higher relationship. Quest: find the legendary "Pie Codex" — pre-war recipe collection. Her whisper is contagious — others speak quietly near her. |

---

### Choirboy Vincent

> "Quiet honors student carrying a sawed-off shotgun."

| Field | Value |
|-------|-------|
| **One-Line** | Scholarly child with a deadly secret hidden in his backpack. |
| **Location** | School District (Screen 6,2) — School library |
| **Appearance** | Small, unassuming sprite (14x20). Perfect grades carved into his aura. Clean clothes, neat hair, always has a book. Carries an oversized backpack — where the shotgun hides. Speaks rarely and precisely. Eyes that watch everything. Gets perfect attendance awards. Teachers trust him completely. His locker is full of advanced textbooks. |
| **Role** | Ally (surprise combat), Quest Giver, Informant |
| **Presence** | Overworld, School missions, Bandit Fights (defense) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Secretly carries a sawed-off shotgun — hidden in his backpack. Unleashes it when school is threatened — devastating but one-shot. Runs "academic quests" — complete extra credit for rare items. Knows every building's floor plan from studying. His "perfect student" persona is a perfect cover. Can provide intel on school threats. The shotgun has limited ammo — he only fires when necessary. Quest: discover why he carries the gun (his backstory). His grades are real — he's genuinely smart. |

---

### The Fry Oil Prophet

> "Madman reading futures in bubbling grease."

| Field | Value |
|-------|-------|
| **One-Line** | Insane diviner interpreting destiny in restaurant waste. |
| **Location** | Industrial Zone (Screen 8,4) — Abandoned diner |
| **Appearance** | Gaunt sprite (22x28). Burned clothes covered in grease stains. Eyes wild and unfocused. Carries a pot of used fry oil constantly bubbling. Makes predictions while stirring. Has a collection of discarded restaurant equipment. Smells like old french fries. Speaks in prophetic riddles. His "temple" is a converted fryer station. |
| **Role** | Quest Giver, Informant (unreliable), Support (buffs) |
| **Presence** | Overworld, Night missions, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Reads "the grease" for prophecy — vague but sometimes accurate. Provides "fry oil blessings" — temporary buffs with strange effects. Runs "ingredient quests" — collect specific oils for rituals. His predictions are cryptic but hint at upcoming events. Can identify "tainted oil" — poisoned food. His madness is partly an act — he sees more than he lets on. Offers rare "prophecy quests" with high rewards. Quest: retrieve his lost "sacred spoon" from a bandit. His oil can reveal hidden messages when heated. |

---

### Dirtshoe Mallory

> "Scavenger girl who never removes her steel-toed boots."

| Field | Value |
|-------|-------|
| **One-Line** | Urban survivor with boots made for kicking through wreckage. |
| **Location** | Industrial Zone (Screen 8,2) — Scrap yards |
| **Appearance** | Tough sprite (16x22). Covered head to toe in grime and debris. Massive steel-toed boots that are basically weapons. Carries a bag of salvage and a pry bar. Hair is perpetually tangled. Has a collection of "useful junk" pinned to her clothes. Never sits — always moving, always scavenging. Her boots have been reinforced many times. |
| **Role** | Shopkeeper (scrap, salvage), Quest Giver, Ally (combat) |
| **Presence** | Overworld, Scrap yards, Bandit Fights (opportunist) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Sells scrap metal and salvage — vehicle repairs, crafting materials. Her steel-toed boots are a weapon — devastating kicks. Runs "scavenger quests" — find specific items in rubble. Knows every scrap pile in the city — where to find what. Her boots make her fast in combat — extra movement. Can identify valuable salvage others miss. She never removes her boots — sleeps in them. Quest: find the "perfect piece" she's been searching for. Her salvage network is unmatched. |

---

### Old Lady Resin

> "Makes narcotic candies from flower syrup."

| Field | Value |
|-------|-------|
| **One-Line** | Sweet-toothed chemist brewing mind-altering confections. |
| **Location** | Residential District (Screen 2,5) — Hidden candy workshop |
| **Appearance** | Ancient sprite (16x24). Sweet grandmother appearance hides a chemist's mind. Wears an apron full of candy stains. Carries jars of colorful syrups. Has a collection of molds — animals, skulls, flowers. Smells constantly like candy and herbs. Her workshop is a candy paradise. Speaks in a warm, grandmotherly tone — completely disarming. |
| **Role** | Shopkeeper (consumables, effects), Quest Giver, Informant |
| **Presence** | Overworld (hidden), Sewers, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Creates "candies" with various effects — healing, energy, hallucinations, pain relief. Her "flower syrup" comes from Old Bloom Pike's gardens. Runs "ingredient quests" — collect rare flowers for new recipes. Her candies are technically illegal but widely used. Can craft custom effects for trusted clients. Her "special" candies provide combat buffs. Her grandmother persona hides a sharp business mind. Quest: discover her "secret recipe" — the one that made her famous. Her products are sought by all factions. |

---

### Pastor Hume

> "Televised preacher with corporate sponsors."

| Field | Value |
|-------|-------|
| **One-Line** | Holier-than-thou broadcaster selling salvation in thirty-second spots. |
| **Location** | Town Square (Screen 4,4) — Broadcast studio |
| **Appearance** | Polished sprite (24x28). Perfect suit, perfect hair, perfect smile. Carries a bible with corporate logos on the cover. Has sponsor patches on his sleeves. Speaks in thundering public speaker tones. His studio is high-tech — a contrast to the ruins outside. Has a team of camera operators and makeup artists. His smile never reaches his eyes. |
| **Role** | Quest Giver, Informant (selective), Shopkeeper (religious items) |
| ** Presence** | Overworld, Broadcast missions, Side-scrolling missions |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Runs "salvation quests" — donate to his church for rewards. His broadcasts provide city-wide information (like Mother Static). Has corporate sponsors — some questionable. Sells "blessed" items that are mostly show. His "prayers" are actually tactical coordinates in code. Can provide intel on corporate activities. His audience is huge — his word influences many. Quest: expose his fake miracles or work with him. His "sponsors" are actually gang front companies. |

---

### The Playground Warden

> "Oversees recess with a riot shield."

| Field | Value |
|-------|-------|
| **One-Line** | Over-protective guardian maintaining order on the schoolyard. |
| **Location** | School District (Screen 6,2) — School playground |
| **Appearance** | Bulky sprite (26x30). Wears a custodian uniform with padding underneath. Carries a massive riot shield — always at the ready. Has a whistle around his neck and a flashlight on his belt. Moves with slow, deliberate purpose. Speaks in exaggerated " recess is over" commands. Has a walkie-talkie crackling with school traffic. His presence commands respect — and fear. |
| **Role** | Quest Giver, Ally (defense), Informant |
| **Presence** | Overworld, School defense, Bandit Fights (school attacks) |
| **Presence Context** | Overworld NPC |
| **Unique Behaviors** | Protects the school playground with intense dedication. His riot shield can protect multiple children at once. Runs "security quests" — fortify the school against threats. Knows every entrance and exit — secret passages. Coordinates with Miss Lattice on school defense. His whistle signals "all clear" or "lockdown." Can call for NPC reinforcements during attacks. His shield is also a weapon — slamming enemies. Quest: help him prepare for the "big attack" he senses coming. His vigilance never sleeps. |

---

## NPC Quick Reference

| NPC | Role | Location | Appears In | Presence Context | Key Function |
|-----|------|----------|------------|------------------|--------------|
| The Milk Runner | Quest Giver, Supplier | Residential (3,2) | Overworld, Supply | Overworld NPC | Essential deliveries |
| Sable June | Shopkeeper, Informant | School (6,3) | Overworld, Sewers | Overworld NPC | Tattoo effects |
| The Marble Kid | Quest Giver, Gambler | School (6,2) | Overworld | Overworld NPC | Street games |
| Whisper Anne | Shopkeeper, Informant | School (6,4) | Overworld, Sewers | Overworld NPC | Recipe books |
| Choirboy Vincent | Ally, Quest Giver | School (6,2) | Overworld, Defense | Overworld NPC | Surprise combat |
| The Fry Oil Prophet | Quest Giver, Support | Industrial (8,4) | Overworld, Night | Overworld NPC | Prophecy, buffs |
| Dirtshoe Mallory | Shopkeeper, Ally | Industrial (8,2) | Overworld, Fights | Overworld NPC | Scrap, combat |
| Old Lady Resin | Shopkeeper, Quest Giver | Residential (2,5) | Overworld, Sewers | Overworld NPC | Candy effects |
| Pastor Hume | Quest Giver, Informant | Town Square (4,4) | Overworld, Broadcast | Overworld NPC | Corporate religion |
| The Playground Warden | Quest Giver, Ally | School (6,2) | Overworld, Defense | Overworld NPC | School protection |

---

## Connections to Previous Batches

These NPCs create cross-connections with previous batches:

- **Sable June** sources ink from **Old Bloom Pike's** grave flowers
- **Whisper Anne** and **Miss Lattice** share the school library space
- **Choirboy Vincent** trains with **Little Saint Kev** — both are child fighters
- **The Milk Runner** supplies **Pie Widow Elsin** — formula for her glow pies
- **Old Lady Resin's** flower syrup comes from **Old Bloom Pike's** gardens
- **The Fry Oil Prophet** was once **Candlemouth Joan**'s colleague at the refinery
- **Dirtshoe Mallory** salvages parts for **Rivet Jack's** vehicle upgrades
- **The Playground Warden** coordinates with **Miss Lattice** on school defense
- **Pastor Hume** competes with **Father Morrow** and **Father Coal** for congregation
- **The Marble Kid** owes money to the **Bakery Syndicate** — connected to **Brickboy Lenn**
- **Choirboy Vincent** and **The Playground Warden** both protect the school

---

## Future Batches

Batch 6 will introduce:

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

- **Youth economy** (The Marble Kid, Dirtshoe Mallory) as survival strategy
- **Street-level services** (The Milk Runner) essential to city function
- **Substance trade** (Old Lady Resin, The Fry Oil Prophet) expanding illegal markets
- **Corporate religion** (Pastor Hume) merging faith with commerce
- **School security** (The Playground Warden, Choirboy Vincent) unique child NPCs
- **Tattoo system** (Sable June) providing persistent buffs
- **Knowledge preservation** (Whisper Anne) as resistance activity
- **Hidden economies** — many NPCs operate "hidden" shops requiring relationship to access