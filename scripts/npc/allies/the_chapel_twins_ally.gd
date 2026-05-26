# scripts/npc/allies/the_chapel_twins_ally.gd
# The Chapel Twins — Ally Combat Script
# Synchronized Crossfire: fires two projectiles from offset positions simultaneously.
class_name TheChapelTwinsAlly
extends "res://scripts/npc/ally_npc.gd"

## Offset distance between the two twins for crossfire positioning.
@export var twin_offset: float = 24.0

## Projectile speed for crossfire bolts.
@export var projectile_speed: float = 300.0


func _ready() -> void:
	npc_id = "the_chapel_twins"
	npc_name = "The Chapel Twins"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — dual ranged crossfire
	ally_health = 90.0
	ally_max_health = 90.0
	ally_damage = 12.0  # Per projectile (24 total if both hit)
	ally_attack_range = 128.0
	ally_attack_cooldown = 1.8

	follow_distance = 52.0
	follow_speed = 145.0

	super._ready()


## Override assist_in_combat for synchronized crossfire behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_perform_crossfire()
			_attack_timer = ally_attack_cooldown


func _perform_crossfire() -> void:
	if _target == null or not is_instance_valid(_target):
		return

	# Fire two projectiles from offset positions (simulating twin positions)
	var direction := (_target.global_position - global_position).normalized()
	var perpendicular := Vector2(-direction.y, direction.x)

	var origin_a := global_position + perpendicular * twin_offset
	var origin_b := global_position - perpendicular * twin_offset

	_fire_projectile(origin_a, direction)
	_fire_projectile(origin_b, direction)


func _fire_projectile(origin: Vector2, direction: Vector2) -> void:
	# Apply damage directly to target (simplified projectile — instant hit)
	if _target and is_instance_valid(_target):
		var dist := origin.distance_to(_target.global_position)
		if dist <= ally_attack_range and _target.has_method("take_damage"):
			_target.take_damage(ally_damage)


## Override single-target attack to use crossfire instead.
func _perform_attack() -> void:
	_perform_crossfire()
