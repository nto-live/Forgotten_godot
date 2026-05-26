# Grand Opera Theater

## Overview

The Grand Opera Theater is a Cathedral-style POI located in the City Center's cultural corridor (Screen 6,3). Once the crown jewel of the city's performing arts scene, the theater has been shuttered for years after a fire gutted the upper balconies. The lobby is still intact — gilded mirrors, velvet ropes, a chandelier hanging by a thread — but the auditorium is a charred shell. Squatters and failed performers haunt the wings.

What makes the theater special is its **basement**: a sealed-off orchestra pit that descends into a forgotten rehearsal hall beneath the stage. Down there, a reclusive former conductor named **Maestro Velluto** has been living in self-imposed exile, endlessly rehearsing with an imaginary orchestra. He is non-hostile by default — a tragic figure who offers Charlie a unique opera-based ability if spoken to peacefully. However, killing him unlocks a hidden achievement: **"Standing Ovation"**.

This creates a moral choice: gain the ability through dialogue (befriend path), or kill the Maestro for the achievement and forfeit the ability permanently on that save file.

---

## Location Details

| Field | Value |
|-------|-------|
| **Region** | City Center |
| **Screen** | 6,3 |
| **POI Type** | Cathedral (large interior, multi-floor) |
| **Difficulty** | Medium (theater wings have enemies; basement is combat-free unless player attacks Maestro) |
| **Theme** | Burnt gold, charred wood, faded crimson velvet, spotlight white |

---

## POI Layout (Side-Scrolling Interior)

```
Floor 3:  [UPPER BALCONY — collapsed, hazard zone, loot]
Floor 2:  [STAGE & WINGS — main combat area, enemy waves]
Floor 1:  [LOBBY — safe zone, entry point, chandelier]
Basement: [ORCHESTRA PIT — hidden area, Maestro Velluto, no enemies]
```

### Floor 1 — Lobby (Entry)

Charlie enters from the overworld into the theater lobby. Gilded mirrors line the walls. The chandelier sways overhead (environmental hazard if shot — drops and damages anything below). A ticket booth NPC sells consumables.

**NPCs:**
- **Usher Graves** — Skeletal old man in a moth-eaten tuxedo, still checking tickets. Shopkeeper (sells health items, a "playbill" lore item, and a "backstage pass" key item needed to reach Floor 3).

### Floor 2 — Stage & Wings (Combat)

The main auditorium. Rows of burnt seats, a collapsed proscenium arch, and the stage itself. Enemy squatters (failed performers turned violent) attack in waves. The wings have ladders up to Floor 3 and a trapdoor down to the Basement (locked until combat is cleared).

**Enemies:**
- Stagehand Thugs (melee, throw sandbags)
- Spotlight Snipers (ranged, perched on catwalks)
- The Understudy (mini-boss, mimics Charlie's melee attacks)

### Floor 3 — Upper Balcony (Hazard/Loot)

Accessible only with the backstage pass. Collapsed flooring creates platforming challenges. Contains a rare loot chest (opera mask cosmetic + XP cache). No enemies — pure traversal hazard.

### Basement — Orchestra Pit (Maestro Velluto)

Accessed via the trapdoor on the stage after clearing Floor 2. A spiral staircase descends into a dusty rehearsal hall filled with music stands, scattered sheet music, and a single spotlight illuminating a conductor's podium. **Maestro Velluto** stands at the podium, conducting silence.

---

## NPCs

### Usher Graves

| Field | Value |
|-------|-------|
| **NPC ID** | `usher_graves` |
| **Presence Context** | Side-Scroller Mission NPC |
| **Role** | Shopkeeper |
| **Location** | Floor 1 (Lobby) |
| **Description** | Ancient usher who refuses to acknowledge the theater is closed. Sells items from behind the ticket booth glass. |

**Shop Inventory:**
| Item | Price | Notes |
|------|-------|-------|
| Health Bottle | 15 | Standard healing |
| Playbill | 5 | Lore item — lists the last performance (hints at Maestro Velluto) |
| Backstage Pass | 50 | Key item — unlocks Floor 3 access |
| Smelling Salts | 30 | Revive consumable (restores 3 HP on death, auto-consumed) |

---

### Maestro Velluto

| Field | Value |
|-------|-------|
| **NPC ID** | `maestro_velluto` |
| **Presence Context** | Side-Scroller Mission NPC |
| **Role** | Trainer (ability grant), Optional Kill Target |
| **Location** | Basement (Orchestra Pit) |
| **Description** | A gaunt man in a tattered tailcoat, conducting an invisible orchestra with a broken baton. His eyes are closed. He has not spoken to another person in years. |

**Interaction — Peaceful (Befriend Path):**
1. Charlie approaches and presses Interact.
2. Maestro Velluto opens his eyes, startled.
3. Dialogue sequence: Velluto recognizes Charlie as a fellow opera man (Charlie is a mob boss opera singer). He offers to teach Charlie a lost vocal technique.
4. **Ability Granted: "Resonant Crescendo"** — A charged voice attack that deals area damage in a cone and briefly stuns enemies. Uses the voice_operatic_scream input but with a hold-to-charge mechanic (2 second charge for full effect). Costs 5 ammo.
5. Velluto returns to conducting. He can be spoken to again for lore dialogue but the ability is a one-time grant.

**Interaction — Kill (Achievement Path):**
1. Charlie attacks Maestro Velluto instead of interacting.
2. Velluto does not fight back. He has 1 HP. He falls immediately.
3. His last words: *"...the music... stops..."*
4. **Achievement Unlocked: "Standing Ovation"** — *Silenced the last conductor.*
5. The ability "Resonant Crescendo" is permanently locked on this save file.
6. A single rare drop: **Velluto's Baton** — a melee weapon with +2 damage and a unique swing animation (conductor's flourish).

**Design Intent:** This is a classic "kill the NPC for loot vs. spare for utility" choice. The achievement is the only way to get "Standing Ovation" and Velluto's Baton, but the Resonant Crescendo ability is arguably more valuable for combat. Speedrunners and completionists will need multiple playthroughs.

---

## Achievement: Standing Ovation

| Field | Value |
|-------|-------|
| **ID** | `standing_ovation` |
| **Name** | Standing Ovation |
| **Description** | Silenced the last conductor. |
| **Trigger** | Kill Maestro Velluto in the Grand Opera Theater basement. |
| **Rarity** | Rare (hidden achievement — not shown in list until unlocked) |
| **Exclusive With** | Resonant Crescendo ability (cannot have both on same save) |

---

## Ability: Resonant Crescendo

| Field | Value |
|-------|-------|
| **ID** | `resonant_crescendo` |
| **Name** | Resonant Crescendo |
| **Input** | Hold `voice_operatic_scream` for 2 seconds, release |
| **Effect** | Cone-shaped sonic blast dealing 8 damage + 1.5s stun to all enemies in range |
| **Cost** | 5 ammo |
| **Range** | 4 tiles forward, 60° cone |
| **Cooldown** | 6 seconds |
| **Source** | Maestro Velluto (peaceful interaction only) |
| **Exclusive With** | Standing Ovation achievement / Velluto's Baton |

---

## Connecting Screens

The Grand Opera Theater is entered from Screen 6,3 in the City Center overworld. It does not connect to any traversal legs. The screen sits between the Cathedral District (east) and the Town Square (west), placing it in the city's cultural corridor.

---

## Region NPC Roster Addition

| NPC | Screen | Presence Context | Role |
|-----|--------|-----------------|------|
| Usher Graves | 6,3 (inside POI) | Side-Scroller Mission | Shopkeeper |
| Maestro Velluto | 6,3 (inside POI, basement) | Side-Scroller Mission | Trainer / Kill Target |

---

## Notes

- The theater's thematic connection to Charlie (opera singer mob boss) makes it feel personal — this is *his* world, and Velluto is a mirror of what Charlie could have been without the mob.
- The "kill for achievement vs. spare for ability" choice is the first of its kind in the game and sets a precedent for future moral dilemmas.
- The Resonant Crescendo ability is intentionally strong to make the choice painful. Velluto's Baton is good but not game-changing, so the achievement is the real draw for killing him.
- Floor 2 combat difficulty is tuned to Medium — the theater should be accessible once the player has cleared a few other city POIs.
- The basement trapdoor only opens after Floor 2 is cleared, preventing the player from rushing to Velluto without engaging with the level.
