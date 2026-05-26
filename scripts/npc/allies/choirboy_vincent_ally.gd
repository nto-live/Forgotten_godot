# scripts/npc/allies/choirboy_vincent_ally.gd
# Choirboy Vincent — Ally Combat Script
# Sawed-off shotgun: high damage, very short range, limited ammo (12 shots).
class_name ChoirboyVincentAlly
extends "res://scripts/npc/ally_npc.gd"

## Maximum ammo for the sawed-off shotgun.
@export var max_ammo: int = 12

## Current ammo remaining.
var current_ammo: int = 12


func _ready() -> void:
	npc_id = "choirboy_vincent"
	npc_name = "Choirboy Vincent"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — sawed-off shotgun
	ally_health = 80.0
	ally_max_health = 80.0
	ally_damage = 35.0  # Very high close-range damage
	ally_attack_range = 48.0  # Very short range — shotgun
	ally_attack_cooldown = 2.0

	follow_distance = 32.0
	follow_speed = 150.0

	current_ammo = max_ammo
	super._ready()


## Override start_following to reset ammo when entering combat.
func start_following() -> void:
	super.start_following()
	current_ammo = max_ammo


## Override assist_in_combat for shotgun behavior with limited ammo.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	if current_ammo <= 0:
		return  # Out of ammo — cannot attack
	_find_target()
	if _target and is_instance_valid(_target):
		var dist := global_position.distance_to(_target.global_position)
		if dist <= ally_attack_range and _attack_timer <= 0.0:
			_fire_shotgun()
			_attack_timer = ally_attack_cooldown


func _fire_shotgun() -> void:
	if _target == null or not is_instance_valid(_target):
		return
	if current_ammo <= 0:
		return

	current_ammo -= 1
	if _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


## Override _perform_attack to use shotgun.
func _perform_attack() -> void:
	_fire_shotgun()
