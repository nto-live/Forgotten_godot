# scripts/npc/allies/the_choir_marshal_ally.gd
# The Choir Marshal — Ally Combat Script
# Escort overwatch: ranged attacks that prioritize enemies nearest to the player.
class_name TheChoirMarshalAlly
extends "res://scripts/npc/ally_npc.gd"


func _ready() -> void:
	npc_id = "the_choir_marshal"
	npc_name = "The Choir Marshal"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — escort overwatch ranged
	ally_health = 95.0
	ally_max_health = 95.0
	ally_damage = 18.0
	ally_attack_range = 144.0  # Long range overwatch
	ally_attack_cooldown = 1.6

	follow_distance = 60.0  # Stays back for overwatch position
	follow_speed = 135.0

	super._ready()


## Override assist_in_combat for escort overwatch behavior.
## Prioritizes enemies closest to the player, not closest to self.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target_near_player()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_perform_overwatch_shot()
			_attack_timer = ally_attack_cooldown


## Find the enemy closest to the player (escort priority).
func _find_target_near_player() -> void:
	var player := _get_player()
	if player == null:
		_target = null
		return

	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest_to_player: Node2D = null
	var nearest_dist := INF

	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		# Must be within our attack range from our position
		var dist_from_self := global_position.distance_to(enemy.global_position)
		if dist_from_self > ally_attack_range:
			continue
		# Prioritize by distance to player
		var dist_to_player := player.global_position.distance_to(enemy.global_position)
		if dist_to_player < nearest_dist:
			nearest_to_player = enemy
			nearest_dist = dist_to_player

	_target = nearest_to_player


func _perform_overwatch_shot() -> void:
	if _target and is_instance_valid(_target) and _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


## Override _perform_attack to use overwatch shot.
func _perform_attack() -> void:
	_perform_overwatch_shot()


## Override _find_target to use player-proximity targeting.
func _find_target() -> void:
	_find_target_near_player()
