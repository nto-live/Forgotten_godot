# Audio Design

## Overview

Music is rendered from MIDI source files using the **Genesis (Sega Mega Drive) soundfont**, giving tracks a distinctive 16-bit FM synthesis character that fits the retro aesthetic while sounding grittier and more aggressive than NES chiptune.

**Soundfont**: `GenesiSF.SF2` (Sega Genesis/Mega Drive FM synthesis)
**Format**: WAV (44100 Hz) — converted from MIDI via FluidSynth
**Location**: `audio/music/`

---

## Music Tracks

| # | Filename | Source MIDI | Usage | Description |
|---|----------|-------------|-------|-------------|
| 1 | `d_CR5893.wav` | d_CR5893.mid | Overworld — Streets | Mid-tempo urban groove. General city exploration. |
| 2 | `d_CR5956.wav` | d_CR5956.mid | Combat — Street Levels | Aggressive, driving rhythm. Side-scroller action. |
| 3 | `d_CR6019.wav` | d_CR6019.mid | Overworld — Tension | Darker tone. Plays when threat levels are elevated or in dangerous zones. |
| 4 | `d_CR6022.wav` | d_CR6022.mid | Combat — Boss Fights | Intense, high-energy. Boss encounter theme. |
| 5 | `d_CR6091.wav` | d_CR6091.mid | Overworld — Cathedral/Sewer | Atmospheric, moody. Plays in cathedral district and sewer areas. |
| 6 | `Victory.wav` | — | Level Clear / Victory | Victory fanfare. Plays immediately when a level is cleared or boss is defeated. Lead-in silence trimmed for instant impact. |

---

## Music Assignment by Context

### Overworld Screens
| Screen Type | Track |
|-------------|-------|
| Residential | `d_CR5893` |
| Commercial | `d_CR5893` |
| Industrial | `d_CR6019` |
| Park | `d_CR5893` |
| Cathedral | `d_CR6091` |
| Sewer District | `d_CR6091` |
| Dock | `d_CR6019` |
| Threatened/Invaded screens | `d_CR6019` (overrides normal) |

### Side-Scroller Levels
| Context | Track |
|---------|-------|
| Street combat | `d_CR5956` |
| Cathedral combat | `d_CR6091` |
| Sewer combat | `d_CR6091` |
| Boss fight | `d_CR6022` |
| Level cleared | `Victory` (one-shot, then return to overworld music) |

### UI / Menus
| Context | Track |
|---------|-------|
| Main menu | `d_CR5893` (low volume) |
| Defeat screen | Silence (or muted `d_CR6019`) |
| Victory screen | `Victory` |

---

## Sound Effects (SFX)

SFX are stored in `audio/sfx/` as `.wav` files. Referenced by name in `AudioManager.play_sfx()`.

### Required SFX

| # | Filename | Trigger | Description |
|---|----------|---------|-------------|
| 1 | `hit.wav` | Player/enemy takes damage | Short impact thud |
| 2 | `attack.wav` | Melee attack swing | Whoosh/slash sound |
| 3 | `coin.wav` | Pickup collected / enemy killed | Bright chime |
| 4 | `levelup.wav` | Player levels up | Ascending fanfare (short) |
| 5 | `voiceCry.wav` | Sonic Cry voice attack | Operatic shout, powerful |
| 6 | `voiceScream.wav` | Operatic Scream attack | Higher-pitched scream |
| 7 | `heal.wav` | Woman NPC heals player | Soft chime/sparkle |
| 8 | `dogBark.wav` | Dog barks at enemies | Short bark |
| 9 | `dogAttack.wav` | Monster dog attacks | Aggressive growl/snap |
| 10 | `dogUpgrade.wav` | Dog evolves to adult | Positive jingle |
| 11 | `dogMonsterUpgrade.wav` | Dog evolves to monster | Dark power-up sound |
| 12 | `machinegun.wav` | Machine gun fires | Rapid staccato shot |

### SFX Status
- ⬜ None created yet — all SFX slots are empty placeholders
- AudioManager gracefully handles missing files (no crash, just silence)

---

## Audio Bus Layout

The project needs an audio bus layout with:
- **Master** — overall volume
- **Music** — background music (lower volume, looping)
- **SFX** — sound effects (full volume, one-shot)

This needs to be created in the Godot editor (Audio tab → Add Bus).

---

## Implementation Notes

### AudioManager Integration
```gdscript
# Play music by track name (without extension)
AudioManager.play_music("d_CR5893")

# Play SFX by name (without extension)
AudioManager.play_sfx("hit")

# Stop music
AudioManager.stop_music()
```

### Music Transitions
- When changing screens on the overworld, check if the new screen's music differs from current
- If different, crossfade (or hard-cut for retro feel)
- Entering a side-scroller level: hard-cut to combat music
- Boss phase transitions: music continues (no restart)

### Source MIDI Files
Original MIDI files are preserved in `Assets/music/` alongside the soundfonts for future re-rendering if needed:
- `Assets/music/*.mid` — source MIDI files
- `Assets/music/GenesiSF.SF2` — Genesis/Mega Drive soundfont (primary)
- `Assets/music/Casio_CTK-230_GM.sf2` — Casio General MIDI (alternative, softer)
- `Assets/music/Pac-Man-W2_.sf2` — Pac-Man style (alternative, arcade)
- `Assets/music/SegaPCM_Basses.sf2` — Sega PCM bass patches (supplemental)

### Missing Track: d_CR5390
- Source MIDI exists (`Assets/music/d_CR5390.mid`) but WAV conversion pending
- Intended use: TBD (additional combat or exploration variant)
