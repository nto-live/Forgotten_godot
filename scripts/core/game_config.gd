extends Node
## Global game configuration and tuning constants.
## Dimensions tuned for 320x240 PS1-era resolution with 32x32 character sprites.

# -------------------------------------------------------
# Display / Art Style
# -------------------------------------------------------
const NATIVE_WIDTH := 320
const NATIVE_HEIGHT := 240
const TILE_SIZE := 16        # Base tile size in pixels
const SPRITE_SIZE := 32      # Character sprite size (32x32)
const BOSS_SPRITE_SIZE := 64 # Boss sprite size (64x64)
const PIXELS_PER_UNIT := 1   # 1:1 pixel mapping

# -------------------------------------------------------
# Player Movement (pixels/sec at 320x240)
# -------------------------------------------------------
const PLAYER_MOVE_SPEED := 72.0       # ~4.5 tiles/sec
const PLAYER_ACCELERATION := 12.0
const PLAYER_JUMP_FORCE := 200.0      # Tuned for 240px height
const PLAYER_CLIMB_SPEED := 40.0
const PLAYER_KNOCKBACK_FORCE := 120.0
const PLAYER_INVINCIBILITY := 0.8
const GRAVITY := 480.0                # Feels weighty at this res

# Backdash
const BACKDASH_SPEED := 160.0         # Pixels/sec during dash
const BACKDASH_DURATION := 0.2        # How long the dash lasts
const BACKDASH_COOLDOWN := 0.6        # Cooldown between dashes
const BACKDASH_IFRAMES := 0.13        # Invincibility at start of dash (~4 frames)

# -------------------------------------------------------
# Combat (pixel-based ranges)
# -------------------------------------------------------
const MELEE_DAMAGE := 1
const RANGED_DAMAGE := 2
const MELEE_RANGE := 28.0             # Just under 1 sprite width
const MELEE_KNOCKBACK := 64.0
const PROJECTILE_SPEED := 160.0

# Voice attacks
const SONIC_CRY_RANGE := 80.0         # ~2.5 sprite widths
const SONIC_CRY_DAMAGE := 3
const SONIC_CRY_FORCE := 100.0
const SONIC_CRY_COOLDOWN := 15.0

const OPERATIC_SCREAM_RANGE := 56.0   # ~1.75 sprite widths
const OPERATIC_SCREAM_DAMAGE := 1
const OPERATIC_SCREAM_STUN := 0.5
const OPERATIC_SCREAM_COOLDOWN := 8.0

# -------------------------------------------------------
# Player Starting Stats
# -------------------------------------------------------
const INITIAL_LEVEL := 1
const INITIAL_MAX_LIFE := 10
const INITIAL_MAX_AMMO := 20
const INITIAL_XP_TO_NEXT_LEVEL := 100
const XP_LEVEL_SCALING := 1.1

# -------------------------------------------------------
# Enemy AI (pixel-based ranges)
# -------------------------------------------------------
const ENEMY_DETECTION_RANGE := 140.0  # ~half screen width
const ENEMY_ATTACK_RANGE := 24.0      # Close melee
const ENEMY_KNOCKBACK_FORCE := 48.0

# -------------------------------------------------------
# Camera
# -------------------------------------------------------
const CAMERA_SMOOTHING := 5.0

# -------------------------------------------------------
# Pickups (pixel-based)
# -------------------------------------------------------
const PICKUP_PULL_RADIUS := 96.0
const PICKUP_PULL_SPEED := 96.0
const HEALTH_POTION_AMOUNT := 5
const AMMO_BOX_AMOUNT := 10

# -------------------------------------------------------
# Rewards
# -------------------------------------------------------
const STREET_BRUTE_XP := 10
const STREET_BRUTE_CASH := 5
const RIOT_ENFORCER_XP := 15
const RIOT_ENFORCER_CASH := 8
const RAZOR_HOUND_XP := 12
const RAZOR_HOUND_CASH := 6
const BONE_SOLDIER_XP := 14
const BONE_SOLDIER_CASH := 7
const SMOKE_MYSTIC_XP := 13
const SMOKE_MYSTIC_CASH := 9
const SEWER_CRAWLER_XP := 11
const SEWER_CRAWLER_CASH := 5
const FLOATING_WATCHER_XP := 13
const FLOATING_WATCHER_CASH := 6
const MOLOTOV_JUGGLER_XP := 15
const MOLOTOV_JUGGLER_CASH := 8
const CHAIN_WHIPPER_XP := 20
const CHAIN_WHIPPER_CASH := 10
const MIRROR_PHANTOM_XP := 25
const MIRROR_PHANTOM_CASH := 12
const FIREBALL_GUNNER_XP := 18
const FIREBALL_GUNNER_CASH := 9
const MECH_HARPY_XP := 22
const MECH_HARPY_CASH := 11

# -------------------------------------------------------
# NPC / Quests
# -------------------------------------------------------
const WOMAN_HEAL_AMOUNT := 5
const WOMAN_XP_REWARD := 50
const CAKE_QUEST_XP := 200

# -------------------------------------------------------
# Bandit Encounter Rewards
# -------------------------------------------------------
const BANDIT_ENCOUNTER_HEAL := 3
const BANDIT_ENCOUNTER_AMMO := 5
const BANDIT_ENCOUNTER_BASE_XP := 15
const BANDIT_ENCOUNTER_BASE_CASH := 5
const BANDIT_ENCOUNTER_THREAT_REDUCTION := 0.5

# -------------------------------------------------------
# Inventory
# -------------------------------------------------------
const INVENTORY_MAX_SLOTS := 12  # Hard cap on regular pickups; quest items bypass

# -------------------------------------------------------
# Double Jump / Cathedral
# -------------------------------------------------------
const CATHEDRAL_ELEVATED_MIN_HEIGHT := 140  # pixels above ground
const CATHEDRAL_ELEVATED_MAX_HEIGHT := 180  # pixels above ground
const DOUBLE_JUMP_SPAWN_CHANCE := 1.0       # 100% in medium street when player lacks it

# -------------------------------------------------------
# Quest Items
# -------------------------------------------------------
const ITEM_CRUCIFIX := "Crucifix"
const ITEM_SEWER_KEY := "SewerKey"
# Broken Ski Slope region items
const ITEM_LODGE_SPARE_BATTERY := "LodgeSpareBattery"
const ITEM_AVALANCHE_TALISMAN := "AvalancheTalisman"
const ITEM_LIFT_CABLE_GENERATOR_PART := "LiftCableGeneratorPart"
const ITEM_LIFT_CABLE_PROJECTOR_MOTOR := "LiftCableProjectorMotor"
const ITEM_SNIPER_RIFLE := "SniperRifle"
const ITEM_WARMTH_AMULET := "WarmthAmulet"
# Drive-In Theater region items
const ITEM_DRIVE_IN_MASTER_KEY := "DriveInMasterKey"
const ITEM_LOST_FILM_REEL := "LostFilmReel"
const ITEM_DRAINAGE_MAP := "DrainageMap"
const CURRENCY_TICKET_STUBS := "TicketStubs"

# Items that ignore the inventory cap (quest items + key progression items).
# Treated as a singleton list because GDScript const arrays are read-only.
const QUEST_ITEMS := [
	"Crucifix",
	"SewerKey",
	"DogCollar",
	"FlourBag",
	# Sabbatical hidden items — these are part of the secret progression so they
	# also ignore the regular inventory cap.
	"VintageWineBottle",
	"GoldenPocketWatch",
	"OperaTicketStub",
	"FamilyPhotograph",
	"SilverCigarCase",
	# Sabbatical reward weapon
	"MachineGun",
	# Broken Ski Slope region items
	"LodgeSpareBattery",
	"AvalancheTalisman",
	"LiftCableGeneratorPart",
	"LiftCableProjectorMotor",
	"SniperRifle",
	"WarmthAmulet",
	# Drive-In Theater region items
	"DriveInMasterKey",
	"LostFilmReel",
	"DrainageMap",
	# Double Jump ability
	"DoubleJump",
]

# -------------------------------------------------------
# Scene paths
# -------------------------------------------------------
const SCENE_MAIN_MENU := "res://scenes/main_menu.tscn"
const SCENE_OVERWORLD := "res://scenes/overworld.tscn"
const SCENE_PARK_OVERWORLD := "res://scenes/overworld/park_overworld.tscn"
const SCENE_WASTELANDS_OVERWORLD := "res://scenes/overworld/wastelands_overworld.tscn"
const SCENE_LEVEL_STREET := "res://scenes/level_street.tscn"
const SCENE_LEVEL_CATHEDRAL := "res://scenes/level_cathedral.tscn"
const SCENE_LEVEL_SEWER := "res://scenes/level_sewer.tscn"
const SCENE_LEVEL_PASS := "res://scenes/level_pass.tscn"
const SCENE_BANDIT_ENCOUNTER := "res://scenes/bandit_encounter.tscn"

# -------------------------------------------------------
# Overworld (top-down, screen-based Zelda II style)
# -------------------------------------------------------
const OVERWORLD_SCREEN_WIDTH := 2560   # 8 native screens wide (8 * 320)
const OVERWORLD_SCREEN_HEIGHT := 480   # 2 native screens tall (2 * 240)
const OVERWORLD_GRID_WIDTH := 8        # Screens across
const OVERWORLD_GRID_HEIGHT := 6       # Screens down
const OVERWORLD_PLAYER_SPEED := 64.0
const OVERWORLD_TRANSITION_SPEED := 0.3  # Seconds for screen slide

# -------------------------------------------------------
# Level Generation (side-scroller)
# -------------------------------------------------------
const LEVEL_TILE_SIZE := 16           # Platform tiles
const LEVEL_WIDTH_EASY := 640         # pixels (40 tiles)
const LEVEL_WIDTH_MEDIUM := 800       # pixels (50 tiles)
const LEVEL_WIDTH_HARD := 960         # pixels (60 tiles)
const LEVEL_HEIGHT := 240             # Full screen height
