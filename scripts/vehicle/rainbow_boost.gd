# scripts/vehicle/rainbow_boost.gd
# RainbowBoost — Activatable speed boost with rainbow trail visual.
class_name RainbowBoost
extends Node2D

## Speed multiplier during boost.
@export var boost_multiplier: float = 2.0

## Duration of the boost in seconds.
@export var boost_duration: float = 4.0

## Cooldown after boost ends (seconds).
@export var boost_cooldown: float = 10.0

## Input action to activate boost.
@export var boost_action: String = "boost"

## Reference to the owning vehicle.
var vehicle: VehicleBase = null

## Whether boost is currently active.
var is_boosting: bool = false

## Remaining boost time.
var _boost_timer: float = 0.0

## Cooldown timer.
var _cooldown_timer: float = 0.0

## Trail positions for rainbow effect.
var _trail_points: Array[Vector2] = []

## Maximum trail length.
const MAX_TRAIL_POINTS := 30

## Trail update interval.
var _trail_timer: float = 0.0
const TRAIL_INTERVAL: float = 0.03

## Audio player for boost sound.
var _boost_player: AudioStreamPlayer2D = null

## Rainbow colors for the trail.
var _rainbow_colors: Array[Color] = [
	Color(1.0, 0.0, 0.0),    # Red
	Color(1.0, 0.5, 0.0),    # Orange
	Color(1.0, 1.0, 0.0),    # Yellow
	Color(0.0, 1.0, 0.0),    # Green
	Color(0.0, 0.5, 1.0),    # Blue
	Color(0.5, 0.0, 1.0),    # Indigo
	Color(0.8, 0.0, 0.8),    # Violet
]


func _ready() -> void:
	# Find parent vehicle
	var parent := get_parent()
	if parent is VehicleBase:
		vehicle = parent as VehicleBase

	_setup_boost_audio()


func _process(delta: float) -> void:
	if not vehicle or not vehicle.is_occupied:
		if is_boosting:
			_end_boost()
		return

	# Handle cooldown
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta
		vehicle.boost_available = _cooldown_timer <= 0.0

	# Handle active boost
	if is_boosting:
		_boost_timer -= delta
		if _boost_timer <= 0.0:
			_end_boost()
		else:
			_update_trail(delta)
	else:
		# Fade trail when not boosting
		if _trail_points.size() > 0:
			_trail_timer += delta
			if _trail_timer >= TRAIL_INTERVAL:
				_trail_timer = 0.0
				_trail_points.pop_front()
				queue_redraw()

	# Check for boost activation
	if Input.is_action_just_pressed(boost_action) and _can_boost():
		_start_boost()


func _draw() -> void:
	# Draw rainbow trail
	if _trail_points.size() < 2:
		return

	for i in range(1, _trail_points.size()):
		var color_idx := i % _rainbow_colors.size()
		var alpha := float(i) / float(_trail_points.size())
		var color := _rainbow_colors[color_idx]
		color.a = alpha * 0.8
		var width := 4.0 * alpha
		var from := _trail_points[i - 1] - global_position
		var to := _trail_points[i] - global_position
		draw_line(from, to, color, width)


## Check if boost can be activated.
func _can_boost() -> bool:
	return not is_boosting and _cooldown_timer <= 0.0 and vehicle.boost_available


## Start the boost.
func _start_boost() -> void:
	is_boosting = true
	_boost_timer = boost_duration
	vehicle.boost_available = false
	_trail_points.clear()

	# Start boost audio
	if _boost_player:
		_boost_player.play()


## End the boost.
func _end_boost() -> void:
	is_boosting = false
	_cooldown_timer = boost_cooldown

	# Stop boost audio
	if _boost_player and _boost_player.playing:
		_boost_player.stop()


## Update the rainbow trail positions.
func _update_trail(delta: float) -> void:
	_trail_timer += delta
	if _trail_timer >= TRAIL_INTERVAL:
		_trail_timer = 0.0
		_trail_points.append(global_position)
		if _trail_points.size() > MAX_TRAIL_POINTS:
			_trail_points.pop_front()
		queue_redraw()


## Returns the current speed multiplier (1.0 if not boosting).
func get_speed_multiplier() -> float:
	if is_boosting:
		return boost_multiplier
	return 1.0


## Setup a procedural boost whoosh sound.
func _setup_boost_audio() -> void:
	_boost_player = AudioStreamPlayer2D.new()
	_boost_player.bus = "SFX"
	_boost_player.max_distance = 300.0
	add_child(_boost_player)

	# Generate a rising whoosh sound
	var sample_rate := 22050
	var duration := boost_duration
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()

	for i: int in num_samples:
		var t := float(i) / float(sample_rate)
		# Rising frequency whoosh
		var freq := 100.0 + t * 200.0
		var sample_f := sin(t * freq * TAU) * 0.15
		# Add wind noise
		sample_f += (randf() - 0.5) * 0.2
		# Envelope
		var env := minf(t * 4.0, 1.0) * maxf(1.0 - (t / duration) * 0.3, 0.5)
		sample_f *= env
		var sample_i := clampi(int(sample_f * 16000.0), -32767, 32767)
		data.append(sample_i & 0xFF)
		data.append((sample_i >> 8) & 0xFF)

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = num_samples
	stream.data = data
	_boost_player.stream = stream
