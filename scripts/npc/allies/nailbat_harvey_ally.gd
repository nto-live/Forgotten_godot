# scripts/npc/allies/nailbat_harvey_ally.gd
# Nailbat Harvey — Ally Combat Script
# Bandit fight defender: melee attacks with knockback effect.
class_name NailbatHarveyAlly
extends "res://scripts/npc/ally_npc.gd"

## Knockback force applied to enemies on hit.
@export var knockback_force: float = 120.0


func _ready() -> void:
	npc_id = "nailbat_harvey"
	npc_name = "Nailbat Harvey"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — melee with knockback
	ally_health = 100.0
	ally_max_health = 100.0
	ally_damage = 20.0
	ally_attack_range = 40.0  # Melee bat range
	ally_attack_cooldown = 1.5

	follow_distance = 30.0
	follow_speed = 155.0

	super._ready()


## Override assist_in_combat for melee knockback behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		var dist := global_position.distance_to(_target.global_position)
		if dist <= ally_attack_range and _attack_timer <= 0.0:
			_perform_nailbat_swing()
			_attack_timer = ally_attack_cooldown


func _perform_nailbat_swing() -> void:
	if _target == null or not is_instance_valid(_target):
		return

	# Deal damage
	if _target.has_method("take_damage"):
		_target.take_damage(ally_damage)

	# Apply knockback
	var knockback_dir := (_target.global_position - global_position).normalized()
	if _target.has_method("apply_knockback"):
		_target.apply_knockback(knockback_dir * knockback_force)
	elif _target is CharacterBody2D:
		_target.velocity += knockback_dir * knockback_force


## Override _perform_attack to use nailbat swing.
func _perform_attack() -> void:
	_perform_nailbat_swing()
