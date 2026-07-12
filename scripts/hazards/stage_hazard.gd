class_name StageHazard
extends Area2D
## Base class for side-scrolling level hazards.
## Subclass or configure via exports for specific hazard types.

signal player_hit(damage: int)

enum HazardType { PIT, SPIKES, MOVING_PLATFORM, CRUSHER }

@export var hazard_type: HazardType = HazardType.SPIKES
@export var damage: int = 5
@export var instant_kill: bool = false  # For pits

## Spikes config
@export var toggling: bool = false  # Spikes toggle on/off
@export var toggle_on_time: float = 2.0
@export var toggle_off_time: float = 1.5

## Moving platform config
@export var platform_speed: float = 60.0
@export var platform_path: Array[Vector2] = []  # Local waypoints
@export var platform_wait_time: float = 0.5

## Crusher config
@export var crush_speed: float = 200.0
@export var crush_distance: float = 48.0
@export var crush_telegraph_time: float = 0.8
@export var crush_retract_speed: float = 40.0

var _active := true
var _platform_index := 0
var _platform_direction := 1
var _platform_waiting := false
var _crusher_state: String = "idle"  # "idle", "telegraph", "crushing", "retracting"
var _crusher_origin: Vector2
var _crusher_timer: float = 0.0


func _ready() -> void:
	add_to_group("hazards")
	collision_layer = 0
	collision_mask = 1  # Player layer
	monitoring = true

	match hazard_type:
		HazardType.PIT:
			body_entered.connect(_on_body_entered)
		HazardType.SPIKES:
			body_entered.connect(_on_body_entered)
			if toggling:
				_start_toggle_cycle()
		HazardType.MOVING_PLATFORM:
			# Moving platforms carry the player — use different collision setup
			collision_layer = 4  # Ground layer
			collision_mask = 0
			monitoring = false
		HazardType.CRUSHER:
			body_entered.connect(_on_body_entered)
			_crusher_origin = position
			_start_crush_cycle()


func _process(delta: float) -> void:
	match hazard_type:
		HazardType.MOVING_PLATFORM:
			_process_moving_platform(delta)
		HazardType.CRUSHER:
			_process_crusher(delta)


func _on_body_entered(body: Node2D) -> void:
	if not _active:
		return
	if not body is PlayerSideScroller:
		return

	if instant_kill or hazard_type == HazardType.PIT:
		_apply_damage(body, 9999)
	else:
		_apply_damage(body, damage)


func _apply_damage(player: Node2D, amount: int) -> void:
	player_hit.emit(amount)
	var stats = GameManager.player_stats
	if stats and stats.has_method("take_damage"):
		stats.take_damage(amount)
	elif "is_dead" in player and not player.is_dead:
		player.is_dead = true
		player.velocity = Vector2.ZERO
		if player.has_signal("died"):
			player.died.emit()


# ---------------------------------------------------------------------------
# Spikes Toggle
# ---------------------------------------------------------------------------

func _start_toggle_cycle() -> void:
	while true:
		_active = true
		visible = true
		await get_tree().create_timer(toggle_on_time).timeout
		_active = false
		visible = false
		await get_tree().create_timer(toggle_off_time).timeout


# ---------------------------------------------------------------------------
# Moving Platform
# ---------------------------------------------------------------------------

func _process_moving_platform(delta: float) -> void:
	if platform_path.is_empty() or _platform_waiting:
		return

	var target: Vector2 = platform_path[_platform_index]
	var direction := (target - position).normalized()
	var distance := position.distance_to(target)
	var step := platform_speed * delta

	if step >= distance:
		position = target
		_advance_platform_waypoint()
	else:
		position += direction * step


func _advance_platform_waypoint() -> void:
	_platform_waiting = true
	await get_tree().create_timer(platform_wait_time).timeout
	_platform_waiting = false

	_platform_index += _platform_direction
	if _platform_index >= platform_path.size():
		_platform_direction = -1
		_platform_index = platform_path.size() - 2
	elif _platform_index < 0:
		_platform_direction = 1
		_platform_index = 1


# ---------------------------------------------------------------------------
# Crusher
# ---------------------------------------------------------------------------

func _start_crush_cycle() -> void:
	while true:
		# Idle pause
		await get_tree().create_timer(1.0).timeout
		# Telegraph (visual warning)
		_crusher_state = "telegraph"
		_crusher_timer = crush_telegraph_time
		# Wait for telegraph
		await get_tree().create_timer(crush_telegraph_time).timeout
		# Crush
		_crusher_state = "crushing"
		# Wait for crush to finish (handled in _process)
		await get_tree().create_timer(crush_distance / crush_speed + 0.1).timeout
		# Retract
		_crusher_state = "retracting"
		await get_tree().create_timer(crush_distance / crush_retract_speed + 0.1).timeout
		_crusher_state = "idle"
		position = _crusher_origin


func _process_crusher(delta: float) -> void:
	match _crusher_state:
		"telegraph":
			# Shake slightly as telegraph
			position.x = _crusher_origin.x + randf_range(-1.0, 1.0)
		"crushing":
			position.y += crush_speed * delta
			if position.y >= _crusher_origin.y + crush_distance:
				position.y = _crusher_origin.y + crush_distance
		"retracting":
			position.y -= crush_retract_speed * delta
			if position.y <= _crusher_origin.y:
				position.y = _crusher_origin.y
