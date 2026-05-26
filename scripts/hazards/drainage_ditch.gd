# scripts/hazards/drainage_ditch.gd
# Drainage ditch hazard for the Country Road leg.
# Area2D that forces the player to jump when overlapping. If the player fails
# to jump in time, they take minor damage and are pushed back.
class_name DrainageDitch
extends Area2D

signal player_fell_in
signal player_jumped_over

## Damage dealt if the player falls into the ditch without jumping.
@export var fall_damage := 1
## Upward force applied when the player is forced to jump.
@export var forced_jump_velocity := -350.0
## Time window (seconds) the player has to jump before taking damage.
@export var jump_window := 0.4
## Pushback distance when the player falls in.
@export var pushback_distance := 48.0

var _player_in_ditch := false
var _jump_timer := -1.0
var _player_ref: WeakRef = WeakRef.new()


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	monitoring = true
	collision_layer = 0
	collision_mask = 1  # Player layer


func _physics_process(delta: float) -> void:
	if not _player_in_ditch:
		return

	if _jump_timer > 0.0:
		_jump_timer -= delta

		# Check if the player jumped
		var player = _player_ref.get_ref()
		if player and player is CharacterBody2D:
			if not player.is_on_floor():
				# Player jumped successfully
				_jump_timer = -1.0
				_player_in_ditch = false
				player_jumped_over.emit()
				return

		if _jump_timer <= 0.0:
			# Player failed to jump — apply damage and pushback
			_apply_fall_penalty()


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_ref = weakref(body)
	_player_in_ditch = true
	_jump_timer = jump_window


func _on_body_exited(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_in_ditch = false
	_jump_timer = -1.0
	_player_ref = WeakRef.new()


func _apply_fall_penalty() -> void:
	var player = _player_ref.get_ref()
	if player == null:
		return

	player_fell_in.emit()

	# Apply damage
	if player.has_method("take_damage"):
		player.take_damage(fall_damage)

	# Pushback — move player backward (toward the entrance they came from)
	if player is CharacterBody2D:
		var push_dir := -1.0 if player.velocity.x >= 0 else 1.0
		player.global_position.x += push_dir * pushback_distance
		# Force a small upward bounce
		player.velocity.y = forced_jump_velocity * 0.5

	_player_in_ditch = false
	_jump_timer = -1.0
