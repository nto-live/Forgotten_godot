class_name WeaponData
extends Resource
## Data container for a melee weapon's stats and properties.

@export var weapon_name := "Fists"
@export var weapon_id := "fists"
@export var damage := 2
@export var knockback_force := 100.0
@export var attack_speed := 0.2  ## Duration of attack animation (lower = faster)
@export var range_bonus := 0.0  ## Extra pixels added to base melee range
@export var color := Color(1.0, 1.0, 1.0)  ## Tint for the weapon flash visual

## Buff flags
@export var lifesteal := false  ## Heal 1 HP on kill
@export var armor_pierce := false  ## Ignores shields (RiotEnforcer)
@export var crit_chance := 0.0  ## Chance for double damage (0.0 - 1.0)
@export var stun_duration := 0.0  ## Stuns enemy for this many seconds on hit
@export var fire_damage := 0  ## Extra fire tick damage over 2 seconds
@export var reach_multiplier := 1.0  ## Multiplies total range (for long weapons)

## Description shown in inventory
@export_multiline var description := ""
