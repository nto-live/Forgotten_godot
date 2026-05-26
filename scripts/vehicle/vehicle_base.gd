# scripts/vehicle/vehicle_base.gd
# VehicleBase — base class for all drivable vehicles.
# Handles entry/exit, durability, collision, and respawn mechanics.
class_name VehicleBase
extends CharacterBody2D

signal vehicle_entered(player: Node2D)
signal vehicle_exited(player: Node2D)
signal vehicle_destroyed()
signal vehicle_respawned()

## Maximum durability (hits before destruction).
@export var max_durability: int = 3

## Current durability.
@export var durability: int = 3

## Movement speed while driving.
@export var drive_speed: float = 300.0

## Whether this vehicle is currently occupied by the player.
var is_occupied: bool = false

## Reference to the player currently driving.
var _driver: Node2D = null

## Whether this vehicle has been destroyed.
var _is_destroyed: bool = false

## Respawn timer (seconds). -1 means no respawn.
@export var respawn_time: float = 60.0

## Original spawn position for respawn.
var _spawn_position: Vector2 = Vector2.ZERO

## Interaction area for entry.
@onready var interaction_area: Area2D = $InteractionArea
@onready var collision_area: Area2D = $CollisionArea
@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_spawn_position = global_position
	durability = max_durability

	if interaction_area:
		interaction_area.body_entered.connect(_on_interaction_body_entered)
		interaction_area.body_exited.connect(_on_interaction_body_exited)

	if collision_area:
		collision_area.body_entered.connect(_on_collision_body_entered)


func _physics_process(delta: float) -> void:
	if _is_destroyed:
		return

	# Check for player entry when nearby and not occupied
	if not is_occupied and _player_nearby:
		if Input.is_action_just_pressed("interact"):
			var players: Array[Node] = get_tree().get_nodes_in_group("player")
			if players.size() > 0:
				enter_vehicle(players[0])
				return

	if not is_occupied:
		return

	_handle_driving(delta)

	# Exit vehicle
	if Input.is_action_just_pressed("interact"):
		exit_vehicle()


## Override this in subclasses for custom driving physics.
func _handle_driving(delta: float) -> void:
	# Default: simple 4-directional movement
	var input_dir := Vector2.ZERO
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1
	if Input.is_action_pressed("move_up"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_down"):
		input_dir.y += 1

	velocity = input_dir.normalized() * drive_speed
	move_and_slide()


## Enter the vehicle. Called when the player interacts with it.
func enter_vehicle(player: Node2D) -> void:
	if _is_destroyed or is_occupied:
		return

	is_occupied = true
	_driver = player

	# Hide the player and disable their movement
	if player.has_method("set_vehicle_mode"):
		player.set_vehicle_mode(true)
	else:
		player.visible = false
		player.set_physics_process(false)

	# Move camera to follow the vehicle instead of the player
	var cam := player.get_node_or_null("Camera2D") as Camera2D
	if cam:
		var global_cam_pos := cam.global_position
		cam.get_parent().remove_child(cam)
		add_child(cam)
		cam.position = Vector2.ZERO
		cam.make_current()

	vehicle_entered.emit(player)


## Exit the vehicle. Places the player beside the vehicle.
func exit_vehicle() -> void:
	if not is_occupied or _driver == null:
		return

	is_occupied = false

	# Place player beside the vehicle
	_driver.global_position = global_position + Vector2(32, 0)

	# Move camera back to the player
	var cam := get_node_or_null("Camera2D") as Camera2D
	if cam:
		remove_child(cam)
		_driver.add_child(cam)
		cam.position = Vector2.ZERO
		cam.make_current()

	# Restore player
	if _driver.has_method("set_vehicle_mode"):
		_driver.set_vehicle_mode(false)
	else:
		_driver.visible = true
		_driver.set_physics_process(true)

	vehicle_exited.emit(_driver)
	_driver = null


## Called when the vehicle takes damage (e.g., from enemy attacks or obstacles).
func take_damage(amount: int = 1) -> void:
	if _is_destroyed:
		return

	durability -= amount
	if durability <= 0:
		durability = 0
		_destroy()


## Destroy the vehicle.
func _destroy() -> void:
	_is_destroyed = true

	# Eject the player if occupied
	if is_occupied:
		exit_vehicle()

	# Visual feedback
	if sprite:
		sprite.modulate = Color(0.3, 0.3, 0.3, 0.7)

	# Disable collision
	if collision_area:
		collision_area.set_deferred("monitoring", false)

	vehicle_destroyed.emit()

	# Start respawn timer if applicable
	if respawn_time > 0:
		await get_tree().create_timer(respawn_time).timeout
		_respawn()


## Respawn the vehicle at its original position.
func _respawn() -> void:
	_is_destroyed = false
	durability = max_durability
	global_position = _spawn_position

	if sprite:
		sprite.modulate = Color.WHITE

	if collision_area:
		collision_area.set_deferred("monitoring", true)

	vehicle_respawned.emit()


## Handle NPC/enemy collision while driving — lethal contact.
func _on_collision_body_entered(body: Node2D) -> void:
	if not is_occupied:
		return

	# Lethal to NPCs and enemies on contact
	if body.is_in_group("npcs") or body.is_in_group("enemies"):
		# Show exclamation point at impact location
		_show_impact_exclamation(body.global_position)
		# Permanently remove the NPC
		_permanently_kill_npc(body)


## Show a big "!" on screen at the impact point, then fade it out.
func _show_impact_exclamation(pos: Vector2) -> void:
	var exclaim := Label.new()
	exclaim.text = "!"
	exclaim.add_theme_font_size_override("font_size", 24)
	exclaim.add_theme_color_override("font_color", Color(1.0, 0.2, 0.1))
	exclaim.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	exclaim.add_theme_constant_override("shadow_offset_x", 2)
	exclaim.add_theme_constant_override("shadow_offset_y", 2)
	exclaim.z_index = 100
	exclaim.position = pos - global_position + Vector2(-6, -30)
	add_child(exclaim)

	# Animate: pop up and fade out
	exclaim.scale = Vector2(0.5, 0.5)
	var tween := create_tween()
	tween.tween_property(exclaim, "scale", Vector2(1.5, 1.5), 0.15)
	tween.tween_interval(0.6)
	tween.tween_property(exclaim, "modulate:a", 0.0, 0.3)
	tween.tween_callback(exclaim.queue_free)


## Remove an NPC from the current screen — they respawn when the screen reloads.
func _permanently_kill_npc(body: Node2D) -> void:
	# Remove from the scene immediately (respawns on next screen load)
	body.queue_free()


## Handle player entering interaction range.
var _player_nearby: bool = false

func _on_interaction_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true


func _on_interaction_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
