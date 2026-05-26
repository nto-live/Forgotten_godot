# scripts/npc/allies/brickboy_lenn_ally.gd
# Brickboy Lenn — Ally Combat Script
# Junior enforcer: melee attacks with moderate damage and short range.
class_name BrickboyLennAlly
extends "res://scripts/npc/ally_npc.gd"


func _ready() -> void:
	npc_id = "brickboy_lenn"
	npc_name = "Brickboy Lenn"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — melee enforcer
	ally_health = 110.0
	ally_max_health = 110.0
	ally_damage = 16.0  # Moderate melee damage
	ally_attack_range = 32.0  # Short melee range
	ally_attack_cooldown = 1.2

	follow_distance = 28.0  # Stays close — melee fighter
	follow_speed = 160.0  # Fast to close distance

	super._ready()


## Override assist_in_combat for melee enforcer behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		var dist := global_position.distance_to(_target.global_position)
		if dist <= ally_attack_range and _attack_timer <= 0.0:
			_perform_melee_strike()
			_attack_timer = ally_attack_cooldown


func _perform_melee_strike() -> void:
	if _target and is_instance_valid(_target) and _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


## Override _perform_attack to use melee strike.
func _perform_attack() -> void:
	_perform_melee_strike()
