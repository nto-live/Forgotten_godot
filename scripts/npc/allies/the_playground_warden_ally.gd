# scripts/npc/allies/the_playground_warden_ally.gd
# The Playground Warden — Ally Combat Script
# Riot shield bearer: absorbs damage for the player, does not attack.
class_name ThePlaygroundWardenAlly
extends "res://scripts/npc/ally_npc.gd"

## Damage absorption multiplier (percentage of incoming player damage absorbed).
@export var absorption_rate: float = 0.5

## Range within which the Warden will intercept damage for the player.
@export var shield_range: float = 48.0


func _ready() -> void:
	npc_id = "the_playground_warden"
	npc_name = "The Playground Warden"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — tank/shield bearer (no attack)
	ally_health = 150.0
	ally_max_health = 150.0
	ally_damage = 0.0  # Does not attack
	ally_attack_range = 48.0  # Shield interception range
	ally_attack_cooldown = 0.0  # Not used

	follow_distance = 20.0  # Stays very close to player
	follow_speed = 160.0

	super._ready()


## Override assist_in_combat — Warden does not attack, only shields.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	# Warden positions itself between player and nearest enemy
	_position_for_shield()


## Absorb damage intended for the player.
## Called by the combat system when the player would take damage.
func absorb_damage_for_player(damage: float) -> float:
	if _is_downed:
		return damage  # Cannot absorb when downed

	var player := _get_player()
	if player == null:
		return damage

	var dist := global_position.distance_to(player.global_position)
	if dist > shield_range:
		return damage  # Too far to shield

	var absorbed := damage * absorption_rate
	var passed_through := damage - absorbed
	take_damage(absorbed)
	return passed_through


func _position_for_shield() -> void:
	var player := _get_player()
	if player == null:
		return

	# Find nearest enemy to position between player and threat
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest_enemy: Node2D = null
	var nearest_dist := INF

	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := player.global_position.distance_to(enemy.global_position)
		if dist < nearest_dist:
			nearest_enemy = enemy
			nearest_dist = dist

	if nearest_enemy:
		# Position between player and nearest enemy
		var midpoint := (player.global_position + nearest_enemy.global_position) * 0.5
		var direction := (midpoint - global_position).normalized()
		global_position += direction * follow_speed * get_process_delta_time()


## Override _perform_attack — Warden does not attack.
func _perform_attack() -> void:
	pass


## Override _process_combat to shield instead of fight.
func _process_combat(_delta: float) -> void:
	_position_for_shield()
