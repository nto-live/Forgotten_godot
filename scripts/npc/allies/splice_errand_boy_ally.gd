# scripts/npc/allies/splice_errand_boy_ally.gd
# Splice the Errand Boy — Ally Combat Script
# Quick knife strikes: fast melee attacks with low damage but high attack speed.
class_name SpliceErrandBoyAlly
extends "res://scripts/npc/ally_npc.gd"


func _ready() -> void:
	npc_id = "splice_errand_boy"
	npc_name = "Splice the Errand Boy"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — fast melee, low damage, high speed
	ally_health = 65.0
	ally_max_health = 65.0
	ally_damage = 8.0  # Low damage per hit
	ally_attack_range = 28.0  # Very short melee range
	ally_attack_cooldown = 0.5  # Very fast attack speed

	follow_distance = 24.0  # Stays very close — melee
	follow_speed = 175.0  # Very fast movement

	super._ready()


## Override assist_in_combat for quick knife strike behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		var dist := global_position.distance_to(_target.global_position)
		if dist <= ally_attack_range and _attack_timer <= 0.0:
			_quick_knife_strike()
			_attack_timer = ally_attack_cooldown


func _quick_knife_strike() -> void:
	if _target and is_instance_valid(_target) and _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


## Override _perform_attack to use knife strike.
func _perform_attack() -> void:
	_quick_knife_strike()
