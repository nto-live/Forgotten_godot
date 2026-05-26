# scripts/hazards/rusting_car_cover.gd
# Rusting car cover hazard for the Country Road leg.
# A StaticBody2D obstacle that blocks the player's path. One of the rusted cars
# becomes drivable after the player has reached the Drive-In Theater region
# (gated by region_reached_drive_in_theater flag).
class_name RustingCarCover
extends StaticBody2D

signal car_unlocked

const UNLOCK_CONDITION := "region_reached_drive_in_theater"

## Whether this specific car cover has a drivable car behind it.
@export var has_drivable_car := false

## Scene to instantiate when the drivable car is unlocked.
@export var drivable_car_scene: PackedScene = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

var _is_unlocked := false
var _drivable_car_spawned := false


func _ready() -> void:
	# Check if the drivable car should be available
	if has_drivable_car:
		_is_unlocked = _check_unlock()
		if _is_unlocked and not _drivable_car_spawned:
			_spawn_drivable_car()


func _spawn_drivable_car() -> void:
	if _drivable_car_spawned:
		return
	_drivable_car_spawned = true

	# Remove the static obstacle and replace with a drivable car
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	if sprite:
		sprite.visible = false

	# Spawn the drivable car at this position
	if drivable_car_scene:
		var car_instance := drivable_car_scene.instantiate()
		car_instance.global_position = global_position
		get_parent().add_child(car_instance)
	else:
		# Fallback: instantiate from path
		var car_scene := load("res://scripts/vehicle/drivable_rusted_car.tscn")
		if car_scene:
			var car_instance := car_scene.instantiate()
			car_instance.global_position = global_position
			get_parent().add_child(car_instance)

	car_unlocked.emit()


func _check_unlock() -> bool:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		return dialogue_mgr.evaluate_condition(UNLOCK_CONDITION)

	# Fallback: check GameManager flags
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("has_flag"):
		return game_mgr.has_flag(UNLOCK_CONDITION)

	return false
