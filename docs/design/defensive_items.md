# Defensive Items & Defensive Stats

To complement the stat-boosting collectibles, **100 unique defensive items** are scattered across the overworld grid. These items are added to Charlie's inventory and automatically grant passive protective bonuses, damage reductions, or carry unique cursed/overpowered properties.

---

## Defensive Mechanics

Passive defensive items in Charlie's inventory are evaluated whenever Charlie takes damage in `player_stats.gd`:
1. **Base Defense Reduction**: Each standard defensive item possessed reduces incoming damage by `1` (flat reduction).
2. **Minimum Damage**: Incoming damage cannot be reduced below `1` under standard circumstances.
3. **Cursed Multipliers**: Certain cursed items double incoming damage or apply other major negative tradeoffs.
4. **OP/Broken Reductions**: Certain items ignore standard minimums or grant massive protective shields.

---

## Complete Defensive Item Directory (100 Items)

### Category 1: Standard Protective Gear (Items 1-75)

Possessing any of these items in the inventory provides a **passive defense boost** (reduces incoming damage by `1` per item, up to a maximum of `90%` damage reduction).

| ID | Item Name | Description |
|---|---|---|
| 1 | **Tweed Trenchcoat** | A heavy, double-lined trenchcoat that dampens light blows. |
| 2 | **Leather Elbow Pads** | Simple but sturdy pads worn under your suit jacket. |
| 3 | **Padded Suspenders** | Extra-thick elastic straps that absorb torso impacts. |
| 4 | **Steel-Toed Oxfords** | Elegant dress shoes reinforced with heavy steel caps. |
| 5 | **Reinforced Collar Pins** | Heavy brass pins that keep your collar stiff and secure. |
| 6 | **Starch-Stiffened Shirt** | A crisp white shirt so stiff it resists scrapes. |
| 7 | **Felt Hat Liner** | A secret steel dome inserted inside your fedora. |
| 8 | **Thick Woolen Socks** | Keeps your feet warm and cushions heavy landings. |
| 9 | **Leather Driving Gloves** | Durable cowhide gloves that protect your hands from recoil. |
| 10 | **Heavy Brass Belt Buckle** | A large, polished buckle that acts as a mini gut guard. |
| 11 | **Luciano's Old Badge** | A metal sheriff badge that took a bullet years ago. |
| 12 | **Pawn Shop Pocket Bible** | Stored in your breast pocket; classic bullet-stopper. |
| 13 | **Sturdy Metal Shoehorn** | A solid piece of brass kept in your back pocket. |
| 14 | **Laminated Ledger Folder** | Keeps your extortion accounts dry and your chest safe. |
| 15 | **Wool Fedora Cover** | Waterproof cover that dampens electrical hazards. |
| 16 | **Thick Double-Fold Wallet** | Stuffed full of bills, absorbing low-caliber impact. |
| 17 | **Heavy Silver Flask** | Solid sterling silver, perfect for blocking knives. |
| 18 | **Reinforced Tailor Tape** | Kevlar-woven tape wrapped under your sleeves. |
| 19 | **Industrial Safety Goggles** | Stolen from the scrapyard; protects your eyes. |
| 20 | **Canvas Courier Bag** | A thick mail bag slung across your torso. |
| 21 | **Rubber Sole Inserts** | Insulates you from electrical shocks and wet floors. |
| 22 | **Heavy Iron Keyring** | A dozen heavy brass keys dangling from your belt. |
| 23 | **Thick Silk Scarf** | Protects your neck from thin wire garrotes. |
| 24 | **Hardcover Account Book** | Filled with complex numbers and solid cardboard pages. |
| 25 | **Steel Cigar Tube** | A solid cylinder that absorbs pocket impacts. |
| 26 | **Double-Stitched Lapel** | Extra lining added to your coat collar. |
| 27 | **Braided Leather Cord** | Worn as a stylish but strong utility lasso. |
| 28 | **Asbestos Oven Mitt** | Stolen from Gino's kitchen; protects from fire. |
| 29 | **Pewter Pocket Watch** | A heavy clockwork watch that stops shrapnel. |
| 30 | **Thick Corduroy Trousers** | Heavy fabric that cushions slides and falls. |
| 31 | **Heavy Cast-Iron Skillet** | Worn under your vest like a classic cowboy. |
| 32 | **Tailor's Scissors** | Heavy steel shears kept in your coat pocket. |
| 33 | **Thick Leather Belt** | A wide, heavy belt that protects your midsection. |
| 34 | **Brass Key Organizer** | A compact folder of keys that acts as a metal plate. |
| 35 | **Double-Woven Silk Vest** | Absorbs bullet energy surprisingly well. |
| 36 | **Steel Money Clip Shield** | A custom steel plate welded to your money clip. |
| 37 | **Padded Bowtie** | Secretly padded with foam to protect your throat. |
| 38 | **Silver Pocket Mirror** | A thick metal-backed mirror that reflects danger. |
| 39 | **Durable Utility Sheath** | Thick leather case that blocks accidental cuts. |
| 40 | **Tattooist's Apron** | Heavy canvas coated in protective wax. |
| 41 | **Lodge Cabin Map Case** | Thick waterproof container worn on your chest. |
| 42 | **Wrapped Copper Band** | Worn around the wrist; prevents static charge. |
| 43 | **Heavy Brass knuckles Plate** | A metallic palm shield worn inside your glove. |
| 44 | **Canvas Boot Gaiters** | Protects your lower legs from trash and bites. |
| 45 | **Laminated Identity Card** | A hard plastic card that stops glass splinters. |
| 46 | **Welder's Spark Guard** | A thick leather apron piece covering your chest. |
| 47 | **Steel Pocket Combs** | A set of heavy combs that line your inner pocket. |
| 48 | **Insulated Wire Spool** | Heavy copper wire that grounds electric traps. |
| 49 | **Thick Woolen Cloak** | A heavy cape that shields from acid and wind. |
| 50 | **Padded Suit Shoulders** | Foam inserts that absorb falling ceiling debris. |
| 51 | **Copper Coin Stack** | A roll of pennies that absorbs pocket punches. |
| 52 | **Hardwood Cane Shaft** | Solid hickory cane that can block incoming strikes. |
| 53 | **Brass Inkwell** | A heavy metal flask that stops lower-body attacks. |
| 54 | **Double-Lined Felt Gloves** | Keeps your fingers safe from freezing temperatures. |
| 55 | **Welded Chain Necklace** | Heavy steel links protecting your collarbone. |
| 56 | **Scrapyard Steel Plate** | A raw chunk of steel stuffed in your briefcase. |
| 57 | **Thick Denim Jacket** | Rugged blue collar wear that dampens impact. |
| 58 | **Leather Tool Roll** | A roll of heavy wrenches that lines your back. |
| 59 | **Tin Cigar Box** | A thin metal container worn in your coat pocket. |
| 60 | **Plumber's Pipe Clamp** | A heavy steel clamp that protects your wrist. |
| 61 | **Laminated Theater Ticket** | Hard ticket holder that acts as a mini shield. |
| 62 | **Canvas Belt Pouch** | Padded pouch that cushions hip impacts. |
| 63 | **Heavy Lead Weight** | A scale weight kept in your pocket to stay grounded. |
| 64 | **Stiff Leather Notepad** | Police-style notepad that blocks minor stabs. |
| 65 | **Duct Tape Wrap** | Heavy tape wrapped around your forearm. |
| 66 | **Rubberized Apron** | Resists sewer slime and chemical splashes. |
| 67 | **Thick Brass Armlet** | Deflects standard blade slashes. |
| 68 | **Silver Cigarette Case** | Solid silver case that absorbs torso blows. |
| 69 | **Steel Pocket Ruler** | A heavy folding ruler lining your chest. |
| 70 | **Padded Knee Braces** | Cushions jumps and high-velocity falls. |
| 71 | **Heavy Corduroy Cap** | Padded cap that shields your head from debris. |
| 72 | **Thick Felt Scarf** | Worn tightly to protect your throat from spikes. |
| 73 | **Leather Document Tube** | Hard tube slung over your back to block slashes. |
| 74 | **Steel-Banded Hatband** | Metal strip inside your fedora that absorbs head strikes. |
| 75 | **Copper Watch Chain** | Heavy chain links protecting your midsection. |

---

### Category 2: Cursed Defensive Relics (Items 76-90)

These relics offer a massive protective shield or major positive stats, but carry severe curses that penalize other stats or increase vulnerability!

| ID | Item Name | Stat Benefits | Cursed Cost / Penalty | Description |
|---|---|---|---|---|
| 76 | **Cursed Iron Shackles** | `+5 MAX_LIFE` | `-8 MAX_AMMO` | Restricts movement but makes your skin hard as iron. |
| 77 | **Mark of the Damned** | `+8 MAX_LIFE, +500 CASH` | **Doubles incoming damage!** | An occult brand that burns with dark power. |
| 78 | **Voodoo Doll of the Boss** | `+10 MAX_LIFE` | **Reduces Cash to $0 on pick!** | Transports your pain to an underground effigy. |
| 79 | **Demon Eyes Amulet** | `+4 MAX_LIFE, +150 XP` | **Reduces standard ammo to 0 on pick!** | Gives sight in the dark but drains your weapon reserves. |
| 80 | **Cursed Obsidian Scarab** | `+6 MAX_LIFE` | `-100 XP` | Restores vitality but erases your combat memories. |
| 81 | **Pharaoh's Gold Mask** | `+200 CASH, +100 XP` | `-3 MAX_LIFE` | Pure gold mask that drains your lifeforce. |
| 82 | **Amulet of Screaming Souls** | `+5 MAX_AMMO` | `-2 MAX_LIFE` | Grants magical ammo capacity but tortures your mind. |
| 83 | **Rusty Sewer Hook** | `+3 MAX_LIFE` | `-20 MAX_AMMO` | Hardens your ribs but ruins your aim and holster. |
| 84 | **Coffin Nail Talisman** | `+5 MAX_LIFE` | `-100 CASH` | Taken from a fresh grave; grants dead-like resilience. |
| 85 | **Ring of Withered Flesh** | `+5 MAX_AMMO, +100 XP` | `-4 MAX_LIFE` | Withered ring that shrinks your physical body. |
| 86 | **Grave Soil Sachet** | `+4 MAX_LIFE` | `-50 XP` | Damp soil smelling of decay. Dampens blows. |
| 87 | **Vampiric Cufflinks** | `+3 MAX_LIFE` | **Drains -3 Health on pick!** | Thirsts for blood to unlock its permanent strength. |
| 88 | **Shackles of Avarice** | `+500 CASH` | `-5 MAX_LIFE` | Heavy gold chains that bind your vitality. |
| 89 | **Gothic Plague Mask** | `+4 MAX_LIFE` | `-10 MAX_AMMO` | Protects from airborne toxin but hampers quick reloading. |
| 90 | **Cursed Blood Stone** | `+6 MAX_LIFE` | **Takes -5 Health on collection!** | A crimson gem that drinks your vital fluid. |

---

### Category 3: Near-Broken/OP Defensive Gear (Items 91-99)

Extremely overpowered gear that represents legendary underworld defense.

| ID | Item Name | Defensive Boost | Description |
|---|---|---|---|
| 91 | **Godfather's Titanium Fedora** | `+10 MAX_LIFE` & **Caps incoming damage to 1!** | Bulletproof titanium weaves make you completely unstoppable. |
| 92 | **Cheater's Kevlar Vest** | `+8 MAX_LIFE` & **All standard damage is reduced by 5!** | High-tech armor smuggled from the military docks. |
| 93 | **Absolute Aegis Shield** | `+15 MAX_LIFE` & `+5 MAX_AMMO` | An indestructible golden plating worn inside your suit. |
| 94 | **Luckiest Penny Ever** | `+250 CASH` & **25% chance to dodge damage entirely!** | Shiny coin that alters the laws of probability. |
| 95 | **Luciano's Iron Will** | `+12 MAX_LIFE` & **Full restoration on collection!** | The sheer psychological refusal to die. |
| 96 | **Bulletproof Tuxedo** | `+8 MAX_LIFE` & **Reduces bullet damage to 1!** | Tailored with interwoven liquid-kevlar threads. |
| 97 | **Saint's Golden Halo** | `+10 MAX_LIFE` & **Automatically revives once!** | A bright glowing band of pure holy protection. |
| 98 | **Miraculous Heart Pendant** | `+15 MAX_LIFE` & `+15 MAX_AMMO` | A massive mechanical heart that completely resets your limits. |
| 99 | **Lucifer's Crimson Cloak** | `+10 MAX_LIFE` & **Converts took damage to +1 Cash!** | Demonic silk that turns physical pain into cold cash. |

---

### Category 4: The Screen-Wiper (Item 100)

| ID | Item Name | Action / Stat Effect | Description |
|---|---|---|---|
| 100 | **Doomsday Music Box** | **Instantly kills everything on a combat screen once, then breaks!** | An ornate silver music box. Wind it up to play the song of ultimate destruction. |
