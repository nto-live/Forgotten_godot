class_name SpeedController
extends Node
## Manages player movement speed including run toggle, walk upgrades, and pickups.

## Base movement speed in pixels per second.
@export var base_speed: float = 80.0
## Multiplier applied per walk speed level upgrade.
@export var walk_level_step: float = 0.15
## Multiplier applied while the run button is held.
@export var run_multiplier: float = 1.6

var is_running: bool = false
var _pickup_multiplier: float = 1.0
var _pickup_timer: float = 0.0


func _process(delta: float) -> void:
	# Run state: held button
	is_running = Input.is_action_pressed("run")

	# Tick down pickup timer
	if _pickup_timer > 0.0:
		_pickup_timer -= delta
		if _pickup_timer <= 0.0:
			_pickup_multiplier = 1.0


## Returns the final calculated speed for this frame.
func get_final_speed() -> float:
	var walk_level_mult := 1.0 + _get_walk_speed_level() * walk_level_step
	var run_mult := run_multiplier if is_running else 1.0
	return base_speed * walk_level_mult * run_mult * _pickup_multiplier


## Apply a temporary speed pickup boost.
func apply_speed_pickup(multiplier: float, duration: float) -> void:
	_pickup_multiplier = multiplier
	_pickup_timer = duration


## Returns the remaining duration of the current speed pickup (0 if none active).
func get_pickup_time_remaining() -> float:
	return maxf(0.0, _pickup_timer)


## Returns true if a speed pickup is currently active.
func is_pickup_active() -> bool:
	return _pickup_timer > 0.0


func _get_walk_speed_level() -> int:
	var stats = get_node_or_null("/root/GameManager")
	if stats and "player_stats" in stats and stats.player_stats:
		return stats.player_stats.walk_speed_level
	return 0
