# Dialogue System

## Overview

The dialogue system handles NPC conversations, branching choices, relationship tracking, and quest triggers. It supports the game's dual-path structure — combat-focused players can skip most dialogue, while story-focused players engage deeply with NPCs to unlock alternate endings and the pacifist route.

---

## Architecture

### Node Structure

```
DialogueUI (CanvasLayer)
├── DialoguePanel (NinePatchRect — 8-bit styled frame)
│   ├── PortraitSprite (Sprite2D — NPC face, 32x32)
│   ├── NameLabel (Label — NPC name in 8-bit font)
│   ├── TextLabel (Label — dialogue text, typewriter effect)
│   └── ChoiceContainer (VBoxContainer — branching options)
│       ├── Choice1 (Button)
│       ├── Choice2 (Button)
│       └── Choice3 (Button)
└── AdvanceIndicator (Sprite2D — blinking arrow)
```

### Core Scripts

| Script | Role |
|--------|------|
| `dialogue_manager.gd` | Autoload — loads dialogue data, tracks state, manages flow |
| `dialogue_ui.gd` | Controls the visual panel, typewriter effect, choice display |
| `npc_base.gd` | Base NPC class — triggers dialogue via interaction |
| `relationship_tracker.gd` | Tracks NPC relationship values for story branching |

---

## Dialogue Data Format

Dialogue is stored as JSON resource files in `res://data/dialogue/`. Each NPC has one file.

### File Structure

```json
{
  "npc_id": "woman",
  "conversations": {
    "greeting_default": {
      "lines": [
        { "text": "Hello darling, you look like you could use some rest.", "portrait": "woman_smile" },
        { "text": "Be careful out there, Charlie.", "portrait": "woman_concern" }
      ],
      "next": null
    },
    "greeting_hurt": {
      "condition": "player_hp_below_50",
      "lines": [
        { "text": "Oh no, you're hurt! Let me help you.", "portrait": "woman_worry" }
      ],
      "effect": "heal_player",
      "next": null
    },
    "cake_quest_offer": {
      "condition": "cake_quest_not_started",
      "lines": [
        { "text": "I've been wanting to bake something special.", "portrait": "woman_smile" },
        { "text": "If you find some flour, bring it to me?", "portrait": "woman_hopeful" }
      ],
      "choices": [
        { "text": "Sure, I'll keep an eye out.", "next": "cake_quest_accepted", "relationship": +1 },
        { "text": "I'm busy.", "next": null, "relationship": -1 }
      ]
    },
    "cake_quest_accepted": {
      "lines": [
        { "text": "Wonderful! I'll be here when you find it.", "portrait": "woman_happy" }
      ],
      "effect": "start_cake_quest",
      "next": null
    }
  }
}
```

### Field Reference

| Field | Type | Description |
|-------|------|-------------|
| `text` | String | The dialogue line displayed to the player |
| `portrait` | String | Sprite frame name for the NPC portrait (optional) |
| `condition` | String | Condition ID checked before this conversation activates |
| `effect` | String | Game effect triggered after this conversation completes |
| `choices` | Array | Branching options presented to the player |
| `next` | String/null | Next conversation ID to chain, or null to end |
| `relationship` | int | Relationship change applied when this choice is selected |

---

## Typewriter Effect

Text appears character-by-character at a configurable speed to match the 8-bit aesthetic.

```gdscript
const CHARS_PER_SECOND := 30.0
const SKIP_FILLS_TEXT := true  # Pressing E fills remaining text instantly
```

- First press of E/interact: fills the current line instantly (if still typing).
- Second press of E/interact: advances to next line or closes dialogue.
- If choices are displayed, player uses Up/Down + E to select.

---

## Relationship System

Each NPC has a relationship value (integer) that affects available dialogue branches and story outcomes.

### Relationship Tiers

| Value | Tier | Effect |
|-------|------|--------|
| -5 to -3 | Hostile | NPC refuses to help, some quests locked |
| -2 to -1 | Cold | Minimal dialogue, no bonuses |
| 0 | Neutral | Default starting state |
| 1 to 2 | Friendly | Additional dialogue options unlock |
| 3 to 4 | Trusted | Quest rewards improved, secrets revealed |
| 5+ | Bonded | Unique story paths, sabbatical progress |

### Relationship Sources

- Dialogue choices (+1 or -1 per choice)
- Quest completion (+2 for completing an NPC's quest)
- Gifts/items (+1 per relevant item given)
- Story events (variable, scripted)

### Sabbatical Integration

The sabbatical hidden mechanic requires 5 NPC relationship milestones. These are tracked when any NPC reaches "Bonded" tier (5+) or when specific scripted interactions occur (like completing the Cake Quest).

---

## Conditions System

Conditions gate which conversations are available. They're evaluated at interaction time.

### Built-in Conditions

| Condition ID | Check |
|--------------|-------|
| `player_hp_below_50` | Player HP < 50% of max |
| `player_hp_full` | Player HP == max |
| `has_item_X` | Player has item X in inventory |
| `quest_active_X` | Quest X is currently active |
| `quest_complete_X` | Quest X has been completed |
| `relationship_X_gte_N` | NPC X relationship >= N |
| `poi_cleared_X` | POI at grid position X has been cleared |
| `dog_adopted` | Dog companion has been adopted |
| `sabbatical_complete` | Charlie has returned from sabbatical |

### Condition Priority

When multiple conversations have valid conditions, the system picks the first match in file order. Place more specific conditions before general ones.

---

## Effects System

Effects trigger game state changes after a conversation completes.

### Built-in Effects

| Effect ID | Action |
|-----------|--------|
| `heal_player` | Restore HP by WOMAN_HEAL_AMOUNT |
| `give_xp_N` | Grant N XP to player |
| `give_item_X` | Add item X to inventory |
| `start_quest_X` | Activate quest X |
| `complete_quest_X` | Mark quest X as done, grant rewards |
| `relationship_X_N` | Set NPC X relationship to N |
| `register_sabbatical_X` | Register sabbatical milestone X |

---

## UI Presentation

### Visual Style

- **Panel**: NinePatchRect with 8-bit border (2px dark outline, 1px inner highlight)
- **Position**: Bottom of screen, spanning full width (320px), 64px tall
- **Font**: 8-bit pixel font, white text on dark background
- **Portrait**: 32x32 pixel art, left-aligned in panel
- **Name**: Displayed above portrait in accent color (gold #C8A832)
- **Choices**: Displayed as a vertical list with a blinking cursor indicator

### Input During Dialogue

| Input | Action |
|-------|--------|
| E / Return | Advance text / Select choice |
| Up / Down | Navigate choices |
| ESC | Cannot close dialogue mid-conversation (must finish or reach a choice) |

### Dialogue Blocks Movement

While dialogue is active:
- Player movement is disabled
- Enemy AI pauses (enemies freeze in place)
- HUD remains visible behind the dialogue panel
- Game is effectively paused but without the pause menu

---

## Integration with NPCs

### NPCBase Interaction Flow

1. Player enters NPC's `InteractionArea` → `player_in_range = true`
2. Player presses E → `start_interaction()` called
3. NPC queries `DialogueManager` for the best available conversation
4. `DialogueUI` opens and displays the conversation
5. Player advances through lines, makes choices
6. On completion, effects are applied, relationship updated
7. `end_interaction()` called, player regains control

### Adding a New NPC

1. Create a scene extending `NPCBase`
2. Create a dialogue JSON file in `res://data/dialogue/npc_id.json`
3. Set `npc_name` and any custom interaction logic in the script
4. Place the NPC in the appropriate overworld or level scene
5. Dialogue is automatically loaded by `DialogueManager` based on `npc_id`

---

## Pacifist Route Dialogue

The pacifist route relies heavily on the dialogue system for non-combat solutions:

- **Boss negotiation**: Special dialogue trees available at high relationship tiers
- **Bribery options**: Dialogue choices that spend cash to avoid fights
- **Intimidation**: Available when Charlie's level/reputation is high enough
- **Third-party intervention**: Dialogue with allied NPCs to send them to handle threats

These options only appear when the player has met specific relationship and item conditions, rewarding deep engagement with the story path.
