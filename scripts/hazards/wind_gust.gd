# scripts/hazards/wind_gust.gd
# Wind gust hazard for the Lift Cable leg.
# An Area2D that applies a horizontal force to the player while they overlap,
# pushing them toward the edge of the cable platform.
class_name WindGust
extends Area2D

signal player_entered_wind
signal player_exited_wind

## Horizontal force applied to the player each physics frame (pixels/sec²).
@export var wind_force := 120.0
## Direction of the wind: 1.0 = right, -1.0 = left.
@export var wind_direction := 1.0
## Duration of each gust cycle in seconds.
@export var gust_duration := 2.0
## Pause between gusts in seconds.
@export var gust_pause := 1.5

var _player_ref: WeakRef = WeakRef.new()
var _is_player_in_wind := false
var _gust_timer := 0.0
var _is_gusting := true


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	monitoring = true
	collision_layer = 0
	collision_mask = 1  # Player layer
	_gust_timer = gust_duration


func _physics_process(delta: float) -> void:
	# Cycle between gusting and pausing
	_gust_timer -= delta
	if _gust_timer <= 0.0:
		_is_gusting = not _is_gusting
		_gust_timer = gust_duration if _is_gusting else gust_pause

	if not _is_player_in_wind or not _is_gusting:
		return

	var player = _player_ref.get_ref()
	if player == null:
		_is_player_in_wind = false
		return

	# Apply horizontal wind force to the player
	if player is CharacterBody2D:
		player.velocity.x += wind_force * wind_direction * delta


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_ref = weakref(body)
	_is_player_in_wind = true
	player_entered_wind.emit()


func _on_body_exited(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_is_player_in_wind = false
	_player_ref = WeakRef.new()
	player_exited_wind.emit()
