# scripts/vehicle/drivable_cadillac.gd
# DrivableCadillac — VehicleBase subclass with GTA1-style driving controls,
# pollution effects, and NPC fleeing behavior.
class_name DrivableCadillac
extends VehicleBase

## Pollution damage per second to nearby entities.
@export var pollution_damage_per_second: float = 2.0

## Radius within which NPCs will flee from the Cadillac.
@export var flee_radius: float = 128.0

## Radius within which pollution deals damage.
@export var pollution_radius: float = 64.0

## GTA1-style driving parameters.
@export var acceleration: float = 200.0
@export var brake_force: float = 300.0
@export var friction: float = 100.0
@export var turn_speed: float = 3.0
@export var max_speed: float = 250.0
@export var reverse_max_speed: float = 80.0

## Current forward speed (positive = forward, negative = reverse).
var current_speed: float = 0.0

## Current rotation angle in radians.
var heading: float = 0.0

## Whether pollution effects are active (only while driving).
var _pollution_active: bool = false

## Timer for periodic pollution damage ticks.
var _pollution_tick_timer: float = 0.0
const POLLUTION_TICK_INTERVAL: float = 1.0

## Particle effect node for exhaust smoke.
@onready var exhaust_particles: GPUParticles2D = $ExhaustParticles

## Engine sound player.
var _engine_player: AudioStreamPlayer2D = null
var _engine_stream: AudioStreamWAV = null


func _ready() -> void:
	super._ready()
	# Cadillacs have higher durability
	max_durability = 5
	durability = max_durability
	# drive_speed is used as a reference but we manage speed ourselves
	drive_speed = max_speed
	heading = rotation

	if exhaust_particles:
		exhaust_particles.emitting = false

	# Create engine rumble sound
	_setup_engine_sound()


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
		# Apply friction when parked (in case it was moving when player exited)
		if abs(current_speed) > 0:
			current_speed = move_toward(current_speed, 0.0, friction * delta)
			velocity = Vector2.RIGHT.rotated(heading) * current_speed
			move_and_slide()
		_pollution_active = false
		if exhaust_particles and exhaust_particles.emitting:
			exhaust_particles.emitting = false
		_stop_engine_sound()
		return

	# --- GTA1-style tank controls ---
	# Up = accelerate forward, Down = brake / reverse
	# Left/Right = rotate (only effective while moving)
	var throttle := 0.0
	var steer := 0.0

	if Input.is_action_pressed("move_up"):
		throttle = 1.0
	if Input.is_action_pressed("move_down"):
		throttle = -1.0
	if Input.is_action_pressed("move_left"):
		steer = -1.0
	if Input.is_action_pressed("move_right"):
		steer = 1.0

	# Acceleration / braking
	if throttle > 0:
		# Accelerate forward
		if current_speed < 0:
			# Braking from reverse
			current_speed = move_toward(current_speed, 0.0, brake_force * delta)
		else:
			current_speed = min(current_speed + acceleration * delta, max_speed)
	elif throttle < 0:
		# Brake or reverse
		if current_speed > 0:
			# Braking from forward
			current_speed = move_toward(current_speed, 0.0, brake_force * delta)
		else:
			# Reverse
			current_speed = max(current_speed - acceleration * 0.5 * delta, -reverse_max_speed)
	else:
		# No input — apply friction
		current_speed = move_toward(current_speed, 0.0, friction * delta)

	# Steering — only turn when moving (GTA1 style)
	if abs(current_speed) > 10.0:
		# Turn rate scales with speed for better feel
		var speed_factor: float = clampf(abs(current_speed) / max_speed, 0.3, 1.0)
		var effective_turn: float = turn_speed * speed_factor * delta
		# Reverse steering when going backwards
		if current_speed < 0:
			heading -= steer * effective_turn
		else:
			heading += steer * effective_turn

	# Apply rotation to the node
	rotation = heading

	# Calculate velocity from heading and speed
	velocity = Vector2.RIGHT.rotated(heading) * current_speed
	move_and_slide()

	# Check for NPC hits (distance-based since NPCs have no collision layer)
	if abs(current_speed) > 20.0:
		_check_npc_hits()

	# Pollution and fleeing
	_pollution_active = true
	_process_pollution(delta)
	_process_npc_fleeing()

	if exhaust_particles:
		if abs(current_speed) > 5.0 and not exhaust_particles.emitting:
			exhaust_particles.emitting = true
		elif abs(current_speed) <= 5.0 and exhaust_particles.emitting:
			exhaust_particles.emitting = false

	# Exit vehicle
	if Input.is_action_just_pressed("interact"):
		current_speed = 0.0
		_stop_engine_sound()
		exit_vehicle()
		return

	# Engine sound
	_start_engine_sound()
	_update_engine_pitch()


## Apply periodic pollution damage to nearby enemies/NPCs.
func _process_pollution(delta: float) -> void:
	_pollution_tick_timer += delta
	if _pollution_tick_timer < POLLUTION_TICK_INTERVAL:
		return
	_pollution_tick_timer = 0.0

	var bodies: Array = _get_bodies_in_radius(pollution_radius)
	for body: Node2D in bodies:
		if body == _driver:
			continue
		if body.is_in_group("npcs") or body.is_in_group("enemies"):
			if body.has_method("take_damage"):
				body.take_damage(pollution_damage_per_second)


## Make nearby NPCs flee from the Cadillac.
func _process_npc_fleeing() -> void:
	var npcs: Array[Node] = get_tree().get_nodes_in_group("npcs")
	for npc: Node in npcs:
		if not is_instance_valid(npc) or not npc is Node2D:
			continue
		var dist := global_position.distance_to(npc.global_position)
		if dist <= flee_radius and dist > 0:
			if npc.has_method("flee_from"):
				npc.flee_from(global_position)
			elif npc.has_method("set_fleeing"):
				npc.set_fleeing(true, global_position)


## Get all Node2D bodies within a given radius.
func _get_bodies_in_radius(radius: float) -> Array[Node2D]:
	var results: Array[Node2D] = []
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	for enemy: Node in enemies:
		if is_instance_valid(enemy) and enemy is Node2D:
			if global_position.distance_to(enemy.global_position) <= radius:
				results.append(enemy)
	var npcs: Array[Node] = get_tree().get_nodes_in_group("npcs")
	for npc: Node in npcs:
		if is_instance_valid(npc) and npc is Node2D:
			if global_position.distance_to(npc.global_position) <= radius:
				results.append(npc)
	return results


## Override destroy to add Cadillac-specific effects.
func _destroy() -> void:
	current_speed = 0.0
	if exhaust_particles:
		exhaust_particles.emitting = false
	_stop_engine_sound()
	super._destroy()


func _setup_engine_sound() -> void:
	## Create a procedural engine rumble loop.
	_engine_player = AudioStreamPlayer2D.new()
	_engine_player.bus = "SFX"
	_engine_player.max_distance = 300.0
	add_child(_engine_player)

	# Generate a short looping engine rumble WAV (low frequency buzz)
	var sample_rate := 22050
	var duration := 0.5  # Half-second loop
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()

	for i: int in num_samples:
		var t := float(i) / float(sample_rate)
		# Mix of low frequencies for a rumbling engine sound
		var sample_f := sin(t * 55.0 * TAU) * 0.4  # 55Hz base rumble
		sample_f += sin(t * 110.0 * TAU) * 0.25    # 110Hz harmonic
		sample_f += sin(t * 82.0 * TAU) * 0.2      # 82Hz mid rumble
		# Add some noise/grit
		sample_f += (randf() - 0.5) * 0.15
		var sample_i := clampi(int(sample_f * 16000.0), -32767, 32767)
		# Little-endian 16-bit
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
	_engine_stream = stream
	_engine_player.stream = _engine_stream


func _start_engine_sound() -> void:
	if _engine_player and not _engine_player.playing:
		_engine_player.play()


func _stop_engine_sound() -> void:
	if _engine_player and _engine_player.playing:
		_engine_player.stop()


func _update_engine_pitch() -> void:
	## Adjust pitch based on speed for a revving effect.
	if not _engine_player:
		return
	var speed_ratio := clampf(abs(current_speed) / max_speed, 0.0, 1.0)
	# Pitch ranges from 0.8 (idle) to 1.5 (full speed)
	_engine_player.pitch_scale = 0.8 + speed_ratio * 0.7

## Hit radius for detecting NPCs (half the car width + some margin).
const HIT_RADIUS := 32.0

func _check_npc_hits() -> void:
	## Distance-based NPC hit detection since NPCs have no physics collision layer.
	var all_npcs: Array[Node] = get_tree().get_nodes_in_group("npcs")
	for npc: Node in all_npcs:
		if not is_instance_valid(npc) or not npc is Node2D:
			continue
		var npc_2d: Node2D = npc as Node2D
		var dist := global_position.distance_to(npc_2d.global_position)
		if dist <= HIT_RADIUS:
			_run_over_npc(npc_2d)

	var all_enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	for enemy: Node in all_enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var enemy_2d: Node2D = enemy as Node2D
		var dist := global_position.distance_to(enemy_2d.global_position)
		if dist <= HIT_RADIUS:
			_run_over_enemy(enemy_2d)


func _run_over_npc(npc: Node2D) -> void:
	## Show exclamation and remove the NPC from the current screen.
	_show_hit_exclamation(npc.global_position)

	# Remove from scene (respawns on next screen load)
	npc.queue_free()


func _run_over_enemy(enemy: Node2D) -> void:
	## Show exclamation, award XP, and permanently remove the bandit.
	_show_hit_exclamation(enemy.global_position)

	# Award 50 XP for the roadkill
	if GameManager.player_stats:
		GameManager.player_stats.add_xp(50)

	# Track the kill
	var enemy_name := enemy.name
	if enemy.has_meta("npc_id"):
		enemy_name = str(enemy.get_meta("npc_id"))
	GameManager.set_meta("killed_" + enemy_name, true)

	# Remove from scene
	enemy.queue_free()


func _show_hit_exclamation(pos: Vector2) -> void:
	## Big red "!" at the hit location that pops and fades.
	var exclaim := Label.new()
	exclaim.text = "!"
	exclaim.add_theme_font_size_override("font_size", 24)
	exclaim.add_theme_color_override("font_color", Color(1.0, 0.2, 0.1))
	exclaim.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	exclaim.add_theme_constant_override("shadow_offset_x", 2)
	exclaim.add_theme_constant_override("shadow_offset_y", 2)
	exclaim.z_index = 100
	exclaim.global_position = pos + Vector2(-6, -30)
	get_tree().current_scene.add_child(exclaim)

	# Animate: pop up and fade out
	exclaim.scale = Vector2(0.5, 0.5)
	var tween := create_tween()
	tween.tween_property(exclaim, "scale", Vector2(1.5, 1.5), 0.15)
	tween.tween_interval(0.6)
	tween.tween_property(exclaim, "modulate:a", 0.0, 0.3)
	tween.tween_callback(exclaim.queue_free)
