# Collectible Items & Stat Effects

To reward exploration and mastery of the city, **100 unique collectible items** are scattered across the 8x6 overworld grid. Each item provides a permanent or immediate stat boost to Charlie upon collection.

---

## Stat Effects Reference

| Effect Key | Description |
|---|---|
| `MAX_LIFE` | Permanently increases maximum health (Max Life) and fully heals to the new max. |
| `HEAL` | Instantly restores a portion of Charlie's current health (capped at Max Life). |
| `MAX_AMMO` | Permanently increases maximum ammunition capacity. |
| `AMMO` | Instantly restores a portion of Charlie's current ammunition. |
| `CASH` | Grants immediate spending cash. |
| `XP` | Grants immediate experience points toward the next level. |
| `TICKETS` | Grants ticket stubs for shop purchases. |

---

## Complete Item Directory (100 Items)

### Category 1: Mafia Heirlooms & Gangster Gear (Items 1-20)

| ID | Item Name | Stat Effect | Description |
|---|---|---|---|
| 1 | **Luciano's Gold Cufflinks** | `+1 MAX_LIFE, +100 CASH` | Pure gold cufflinks engraved with the family crest. |
| 2 | **Heavy Brass Knuckles** | `+1 MAX_LIFE` | Lead-weighted knuckles designed for close negotiations. |
| 3 | **Silk Fedora** | `+50 XP, +25 CASH` | A perfectly creased, stylish grey fedora that commands respect. |
| 4 | **Monogrammed Cigar Case** | `+2 MAX_AMMO` | Keeps up to three premium cubans fresh and ready. |
| 5 | **Double-Breasted Vest** | `+1 MAX_LIFE` | Provides subtle armor and maximum style. |
| 6 | **Pocket Watch of the Don** | `+100 XP` | A ticking solid-gold heirloom that reminds you time is money. |
| 7 | **Polished Leather Oxfords** | `+1 MAX_LIFE` | Sleek Italian shoes built for quick footwork. |
| 8 | **Silver Tie Clip** | `+30 CASH` | Holds your tie in place even during intense firefights. |
| 9 | **Engraved Mob Ring** | `+1 MAX_LIFE, +1 MAX_AMMO` | Shows your sworn loyalty to the family syndicate. |
| 10 | **Lucrative Ledger** | `+250 CASH` | Lists undercover businesses paying protection taxes. |
| 11 | **Vintage Bootlegger Flask** | `+5 HEAL, +20 XP` | Filled with smooth, premium prohibition-era whiskey. |
| 12 | **Felt Trilby** | `+40 XP` | A classic hat that adds a touch of mystery to your silhouette. |
| 13 | **Gold-Plated Fountain Pen** | `+50 CASH` | Perfect for signing lucrative and highly illegal contracts. |
| 14 | **Black Onyx Pinky Ring** | `+1 MAX_AMMO` | A heavy ring popular among underbosses. |
| 15 | **Velvet Pocket Square** | `+10 CASH, +20 XP` | Add a dash of elegant red to your breast pocket. |
| 16 | **Steel Money Clip** | `+75 CASH` | Keeps a massive wad of bills neatly organized. |
| 17 | **Ivory Cigar Cutter** | `+1 MAX_AMMO` | Extremely sharp, crafted from rare materials. |
| 18 | **Hand-Tailored Suspenders** | `+1 MAX_LIFE` | High-quality elastic suspenders that never slip. |
| 19 | **Polishing Cloth** | `+15 XP` | Keeps your fedora and weapons looking pristine. |
| 20 | **Lucky Poker Chip** | `+1 TICKETS` | A clay chip from the underground casino. |

---

### Category 2: Street Trash & Found Objects (Items 21-40)

| ID | Item Name | Stat Effect | Description |
|---|---|---|---|
| 21 | **Lucky Shiny Penny** | `+1 CASH, +5 XP` | Heads up! Found in a gutter, but still holds good luck. |
| 22 | **Rusty Iron Spike** | `+5 XP` | A heavy nail from the old railroad tracks. |
| 23 | **Discarded Newspaper** | `+10 XP` | Front page headlines cover your syndicate's latest exploits. |
| 24 | **Empty Soda Can** | `+2 CASH` | Can be recycled or kicked down the sidewalk. |
| 25 | **Tattered Playing Card** | `+10 XP` | The Ace of Spades, stained with grease. |
| 26 | **Lost Car Key** | `+15 CASH` | Belongs to a sedan that has long since been scrapped. |
| 27 | **Broken Pocket Mirror** | `+10 XP` | Shards of glass reflecting the harsh city lights. |
| 28 | **Shiny Soda Tab** | `+2 XP` | Aluminum ring pulled off a vintage cherry cola. |
| 29 | **Cracked Marble** | `+5 XP` | A colorful glass toy lost by a neighborhood kid. |
| 30 | **Discarded Matchbook** | `+5 XP` | Advertising the legendary speakeasy "Club Nero". |
| 31 | **Bent Paperclip** | `+2 XP` | Simple metal wire, surprisingly useful in a pinch. |
| 32 | **Faded Movie Ticket** | `+1 TICKETS` | From the Starlight Drive-In theater. |
| 33 | **Old Shoe Sole** | `+5 XP` | Worn-out leather from a long walk on these mean streets. |
| 34 | **Dull Pocketknife** | `+10 XP` | A small folding knife with a loose blade. |
| 35 | **Loose Copper Wire** | `+5 CASH` | Can be sold to scrap metal dealers in the Industrial Zone. |
| 36 | **Stubby Pencil** | `+2 XP` | Worn down to the eraser, but still writes. |
| 37 | **Soiled Bandage** | `+1 HEAL` | A discarded bandage, clean enough to reuse. |
| 38 | **Scrap Sheet Music** | `+25 XP` | A torn page of the Opera's famous midnight aria. |
| 39 | **Rusty Washer** | `+2 XP` | A simple metal ring found near the warehouses. |
| 40 | **Lost Brass Button** | `+10 XP` | Pop off a police officer's uniform. |

---

### Category 3: Esoteric & Occult Curios (Items 41-60)

| ID | Item Name | Stat Effect | Description |
|---|---|---|---|
| 41 | **Gothic Gargoyle Shard** | `+1 MAX_LIFE` | A piece of stone carved from the Cathedral's roof. |
| 42 | **Mysterious Obsidian Rune** | `+100 XP` | Cold to the touch, engraved with an alien symbol. |
| 43 | **Vial of Holy Water** | `+10 HEAL` | Blessed by Father Dominic himself. |
| 44 | **Aromatic Sage Bundle** | `+20 XP` | Smells of rich herbs, cleanses bad spirits. |
| 45 | **Polished Jade Beetle** | `+1 MAX_AMMO` | An eastern charm said to bring endless ammunition. |
| 46 | **Engraved Silver Crucifix** | `+1 MAX_LIFE` | A ward against the darkness creeping in the sewers. |
| 47 | **Strange Tarot Deck** | `+50 XP` | The Death card is missing. |
| 48 | **Creepy Porcelain Doll Eye** | `+10 XP` | Follows you around with its glassy blue pupil. |
| 49 | **Incense Burner** | `+30 XP` | Emits a sweet, lavender-scented purple smoke. |
| 50 | **Ancient Key Replica** | `+1 TICKETS` | An ornate brass key with a heart-shaped bow. |
| 51 | **Stained Glass Fragment** | `+15 XP` | Vibrant red glass from a shattered cathedral window. |
| 52 | **Small Gargoyle Figurine** | `+1 MAX_LIFE` | A heavy stone replica of a cathedral guardian. |
| 53 | **Dried Rosebud** | `+10 XP` | Stiff and preserved, keeping a faint, sweet smell. |
| 54 | **Bizarre Metal Pentagram** | `+50 XP` | A heavy iron star that hums with low energy. |
| 55 | **Velvet Box of Sage** | `+25 XP` | Rare purification herbs kept in a soft case. |
| 56 | **Carved Bone Dice** | `+10 CASH, +10 XP` | Dice crafted from ancient bone. Always rolls lucky. |
| 57 | **Mystic Rune Stone** | `+40 XP` | Engraved with a glowing cyan symbol. |
| 58 | **Tiny Silver Bell** | `+15 XP` | Ringing it makes your head feel momentarily clear. |
| 59 | **Old Leather Grimoire** | `+150 XP` | A notebook filled with handwritten occult research. |
| 60 | **Feather of a Watcher** | `+20 XP` | Dropped by a flying, mechanical watcher. |

---

### Category 4: Retro High-Tech Gear (Items 61-80)

| ID | Item Name | Stat Effect | Description |
|---|---|---|---|
| 61 | **Encrypted Floppy Disk** | `+100 XP` | Labelled "PROJECT C.H.A.R.L.I.E." in marker. |
| 62 | **Copper Coil** | `+10 CASH` | Essential component for industrial generators. |
| 63 | **Glass Vacuum Tube** | `+20 XP` | A fragile radio tube that glows with a faint orange light. |
| 64 | **Lithium Battery Cell** | `+5 AMMO` | A heavy battery leaking blue chemical fluid. |
| 65 | **Stripped Circuit Board** | `+30 CASH` | Salvaged from an advanced security panel. |
| 66 | **Prototype Diode** | `+25 XP` | Semi-conductor part from the military research lab. |
| 67 | **Magnetic Storage Tape** | `+40 XP` | Reels of data containing secret police operations. |
| 68 | **Glowing Green Resistor** | `+1 MAX_AMMO` | Stabilizes power output for high-tech gear. |
| 69 | **Heavy Iron Magnet** | `+10 XP` | Strong enough to pull metal keys from afar. |
| 70 | **Soldering Iron** | `+15 CASH` | Used for patching up broken electronic components. |
| 71 | **Plexiglass Lens** | `+20 XP` | A focused lens that magnifies distant street hazards. |
| 72 | **Laser Diode** | `+1 MAX_AMMO` | Emits a thin red beam when connected to power. |
| 73 | **Silicon Wafer Piece** | `+50 CASH` | Highly valuable raw material from the factory. |
| 74 | **Alloy Gear Wheel** | `+15 XP` | Built to withstand extreme torque in heavy engines. |
| 75 | **Pneumatic Valve** | `+20 CASH` | Controls high-pressure steam flow. |
| 76 | **Coaxial Cable** | `+10 XP` | Shielded wire used for long-distance signals. |
| 77 | **Tiny LCD Display** | `+35 XP` | A miniature screen that flashes "ERR: 404". |
| 78 | **Transistor Array** | `+20 XP` | Increases amplification power of local transmitters. |
| 79 | **High-Capacity Capacitor** | `+2 MAX_AMMO` | Stores a massive electric charge. |
| 80 | **Handheld Multimeter** | `+40 CASH` | Measures current, voltage, and industrial value. |

---

### Category 5: Decadent Foods & Drinks (Items 81-100)

| ID | Item Name | Stat Effect | Description |
|---|---|---|---|
| 81 | **Stale Glazed Donut** | `+3 HEAL` | A bit hard, but the sugar rush is undeniable. |
| 82 | **Expensive VSOP Brandy** | `+1 MAX_LIFE` | A vintage bottle worth more than most people's cars. |
| 83 | **Hand-Rolled Cuban Cigar** | `+50 XP, +5 AMMO` | A thick, dark cigar that exudes luxury. |
| 84 | **Box of Gourmet Chocolates** | `+8 HEAL` | Imported Swiss dark chocolates filled with cherry liquor. |
| 85 | **Aged Cheddar Wedge** | `+4 HEAL` | Smells awful, but tastes absolutely delicious. |
| 86 | **Sparkling Champagne Bottle** | `+1 MAX_LIFE` | Dom Perignon 1964. Saved for a grand victory. |
| 87 | **Can of Premium Sardines** | `+5 HEAL` | Packed in olive oil. Salty and filling. |
| 88 | **Jar of Pickled Eggs** | `+6 HEAL` | A classic speakeasy bar snack. |
| 89 | **Gourmet Coffee Beans** | `+20 XP` | Dark roast beans that give you an intense energy boost. |
| 90 | **Felt-Wrapped Chocolate Bar** | `+5 HEAL` | Stolen directly from Luciano's private pantry. |
| 91 | **Spiced Beef Jerky** | `+4 HEAL` | Tough to chew, but rich in protein. |
| 92 | **Vintage Port Wine** | `+1 MAX_LIFE` | Rich, sweet red wine aged in oak barrels. |
| 93 | **Fresh Red Apple** | `+3 HEAL` | Surprisingly crisp and juicy for a city apple. |
| 94 | **Crusty Sourdough Roll** | `+3 HEAL` | Baked fresh this morning at Gino's restaurant. |
| 95 | **Tin of Mint Drops** | `+10 XP` | Refreshes your breath and sharpens your focus. |
| 96 | **Rare Honey Jar** | `+7 HEAL` | Sweet, thick golden nectar from upstate. |
| 97 | **Smoked Salmon Slice** | `+5 HEAL` | Cured with maple syrup and alder wood. |
| 98 | **Artisan Cheese Wheel** | `+1 MAX_LIFE` | A large, wax-sealed wheel of gourmet gouda. |
| 99 | **Luxury Caviar Tin** | `+100 CASH` | Belongs in a high-class dinner, sold for a premium. |
| 100 | **The Golden Wedding Cake** | `+3 MAX_LIFE, +3 MAX_AMMO` | An absolute masterpiece of baking, dripping in gold icing. |
