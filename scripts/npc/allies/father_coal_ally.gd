# scripts/npc/allies/father_coal_ally.gd
# Father Coal — Ally Combat Script
# Long-range sniper overwatch: high damage, long cooldown, very long range.
class_name FatherCoalAlly
extends "res://scripts/npc/ally_npc.gd"


func _ready() -> void:
	npc_id = "father_coal"
	npc_name = "Father Coal"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — sniper overwatch
	ally_health = 70.0
	ally_max_health = 70.0
	ally_damage = 40.0  # Very high single-shot damage
	ally_attack_range = 256.0  # Extremely long range
	ally_attack_cooldown = 5.0  # Very slow — sniper pacing

	follow_distance = 72.0  # Stays further back
	follow_speed = 110.0  # Slower movement — positional

	super._ready()


## Override assist_in_combat for sniper overwatch behavior.
## Father Coal stays back and picks off distant targets.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_perform_sniper_shot()
			_attack_timer = ally_attack_cooldown


func _perform_sniper_shot() -> void:
	if _target == null or not is_instance_valid(_target):
		return

	var dist := global_position.distance_to(_target.global_position)
	if dist <= ally_attack_range and _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


## Override _perform_attack to use sniper shot.
func _perform_attack() -> void:
	_perform_sniper_shot()


## Override _find_target to prioritize the most distant enemy (sniper behavior).
func _find_target() -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var farthest: Node2D = null
	var farthest_dist := 0.0

	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to(enemy.global_position)
		if dist <= ally_attack_range and dist > farthest_dist:
			farthest = enemy
			farthest_dist = dist

	_target = farthest
