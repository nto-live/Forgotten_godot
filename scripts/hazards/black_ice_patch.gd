# scripts/hazards/black_ice_patch.gd
# Black ice patch hazard for the Mountain Road leg.
# When the player overlaps, applies a sliding velocity multiplier and reduces friction,
# causing the player to slide uncontrollably.
class_name BlackIcePatch
extends Area2D

signal player_entered_ice
signal player_exited_ice

## Multiplier applied to the player's horizontal velocity while on ice.
@export var slide_velocity_multiplier := 1.8
## How much to reduce the player's effective friction (lower = more sliding).
@export var friction_reduction := 0.15
## The minimum slide speed applied when the player is on the ice.
@export var min_slide_speed := 40.0

var _player_ref: WeakRef = WeakRef.new()
var _original_speed_multiplier := 1.0
var _is_player_on_ice := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	# Ensure monitoring is enabled
	monitoring = true
	collision_layer = 0
	collision_mask = 1  # Player layer


func _physics_process(_delta: float) -> void:
	if not _is_player_on_ice:
		return
	var player = _player_ref.get_ref()
	if player == null:
		_is_player_on_ice = false
		return
	# Apply sliding effect: boost horizontal velocity and reduce deceleration
	if player is CharacterBody2D:
		var current_vx: float = player.velocity.x
		if abs(current_vx) > 1.0:
			# Amplify existing velocity to simulate sliding
			player.velocity.x = current_vx * lerpf(1.0, slide_velocity_multiplier, friction_reduction)
		elif abs(current_vx) < min_slide_speed and abs(current_vx) > 0.1:
			# Maintain a minimum slide speed in the direction of movement
			player.velocity.x = sign(current_vx) * min_slide_speed


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_ref = weakref(body)
	_is_player_on_ice = true
	_original_speed_multiplier = body.speed_multiplier
	# Reduce player's acceleration to simulate low friction
	body.set_speed_multiplier(_original_speed_multiplier * friction_reduction)
	player_entered_ice.emit()


func _on_body_exited(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_is_player_on_ice = false
	# Restore original speed multiplier
	body.set_speed_multiplier(_original_speed_multiplier)
	_player_ref = WeakRef.new()
	player_exited_ice.emit()
