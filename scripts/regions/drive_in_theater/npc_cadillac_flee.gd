# scripts/regions/drive_in_theater/npc_cadillac_flee.gd
# NPC Cadillac Fleeing Behavior — Makes Drive-In Theater NPCs flee
# when a DrivableCadillac approaches. Attach to NPC nodes.
extends Node

@export var flee_distance: float = 80.0
@export var flee_speed: float = 100.0
@export var return_speed: float = 40.0

var _original_position: Vector2 = Vector2.ZERO
var _is_fleeing: bool = false
var _parent: CharacterBody2D = null


func _ready() -> void:
	_parent = get_parent() as CharacterBody2D
	if _parent:
		_original_position = _parent.position


func _physics_process(_delta: float) -> void:
	if not _parent:
		return

	var cadillac := _find_nearest_cadillac()
	if cadillac and _parent.position.distance_to(cadillac.position) < flee_distance:
		_flee_from(cadillac.position)
	elif _is_fleeing:
		_return_to_original()


func _flee_from(threat_pos: Vector2) -> void:
	_is_fleeing = true
	var direction: Vector2 = (_parent.position - threat_pos).normalized()
	_parent.velocity = direction * flee_speed
	_parent.move_and_slide()


func _return_to_original() -> void:
	var distance_to_home: float = _parent.position.distance_to(_original_position)
	if distance_to_home < 4.0:
		_is_fleeing = false
		_parent.velocity = Vector2.ZERO
		_parent.position = _original_position
		return
	var direction: Vector2 = (_original_position - _parent.position).normalized()
	_parent.velocity = direction * return_speed
	_parent.move_and_slide()


func _find_nearest_cadillac() -> Node2D:
	var cadillacs := get_tree().get_nodes_in_group("drivable_cadillac")
	var nearest: Node2D = null
	var nearest_dist: float = INF
	for c in cadillacs:
		if c is Node2D:
			var dist: float = _parent.position.distance_to(c.position)
			if dist < nearest_dist:
				nearest_dist = dist
				nearest = c
	return nearest
