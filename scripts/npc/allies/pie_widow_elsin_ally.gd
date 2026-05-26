# scripts/npc/allies/pie_widow_elsin_ally.gd
# Pie Widow Elsin — Ally Combat Script
# Status-effect pies: throws pies that slow and weaken enemies.
class_name PieWidowElsinAlly
extends "res://scripts/npc/ally_npc.gd"

## Slow effect multiplier applied to enemies hit by pies (0.5 = 50% speed).
@export var slow_multiplier: float = 0.5

## Duration of the slow/weaken effect in seconds.
@export var effect_duration: float = 3.0

## Damage reduction applied to affected enemies (percentage).
@export var weaken_amount: float = 0.25


func _ready() -> void:
	npc_id = "pie_widow_elsin"
	npc_name = "Pie Widow Elsin"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — support (low damage, status effects)
	ally_health = 70.0
	ally_max_health = 70.0
	ally_damage = 5.0  # Minimal direct damage
	ally_attack_range = 100.0  # Pie throwing range
	ally_attack_cooldown = 2.5

	follow_distance = 50.0
	follow_speed = 130.0

	super._ready()


## Override assist_in_combat for pie-throwing support behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_throw_status_pie()
			_attack_timer = ally_attack_cooldown


func _throw_status_pie() -> void:
	if _target == null or not is_instance_valid(_target):
		return

	var dist := global_position.distance_to(_target.global_position)
	if dist > ally_attack_range:
		return

	# Apply minimal damage
	if _target.has_method("take_damage"):
		_target.take_damage(ally_damage)

	# Apply slow effect
	if _target.has_method("apply_slow"):
		_target.apply_slow(slow_multiplier, effect_duration)
	elif _target.has_meta("speed_multiplier"):
		_target.set_meta("speed_multiplier", slow_multiplier)
		_target.set_meta("slow_timer", effect_duration)

	# Apply weaken effect
	if _target.has_method("apply_weaken"):
		_target.apply_weaken(weaken_amount, effect_duration)
	elif _target.has_meta("damage_multiplier"):
		_target.set_meta("damage_multiplier", 1.0 - weaken_amount)
		_target.set_meta("weaken_timer", effect_duration)


## Override _perform_attack to use pie throw.
func _perform_attack() -> void:
	_throw_status_pie()
