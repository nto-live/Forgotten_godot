# scripts/vehicle/vehicle_horn.gd
# VehicleHorn — Horn feature that scares NPCs within range.
class_name VehicleHorn
extends Node2D

## Range within which NPCs will flee when horn is honked.
@export var horn_range: float = 150.0

## Cooldown between honks (seconds).
@export var cooldown: float = 2.5

## Duration NPCs flee for (seconds).
@export var flee_duration: float = 3.0

## Input action for honking.
@export var horn_action: String = "horn"

## Reference to the owning vehicle.
var vehicle: VehicleBase = null

## Audio player for horn sound.
var _horn_player: AudioStreamPlayer2D = null


func _ready() -> void:
	# Find parent vehicle
	var parent := get_parent()
	if parent is VehicleBase:
		vehicle = parent as VehicleBase

	# Create horn audio
	_setup_horn_audio()


func _process(delta: float) -> void:
	if not vehicle or not vehicle.is_occupied:
		return

	# Tick down cooldown on the vehicle
	if vehicle.horn_cooldown_timer > 0.0:
		vehicle.horn_cooldown_timer -= delta

	# Check for horn input
	if Input.is_action_just_pressed(horn_action) and vehicle.horn_cooldown_timer <= 0.0:
		honk()


## Trigger the horn effect.
func honk() -> void:
	if not vehicle:
		return

	vehicle.horn_cooldown_timer = cooldown

	# Play horn sound
	if _horn_player:
		_horn_player.play()

	# Scare nearby NPCs
	var npcs: Array[Node] = get_tree().get_nodes_in_group("npcs")
	for npc: Node in npcs:
		if not is_instance_valid(npc) or not npc is Node2D:
			continue
		var dist := global_position.distance_to((npc as Node2D).global_position)
		if dist <= horn_range:
			if npc.has_method("flee_from"):
				npc.flee_from(global_position)
			elif npc.has_method("set_fleeing"):
				npc.set_fleeing(true, global_position)


## Setup a procedural horn sound.
func _setup_horn_audio() -> void:
	_horn_player = AudioStreamPlayer2D.new()
	_horn_player.bus = "SFX"
	_horn_player.max_distance = 400.0
	add_child(_horn_player)

	# Generate a short horn honk WAV
	var sample_rate := 22050
	var duration := 0.4
	var num_samples := int(sample_rate * duration)
	var data := PackedByteArray()

	for i: int in num_samples:
		var t := float(i) / float(sample_rate)
		# Two-tone horn (like a car horn)
		var sample_f := sin(t * 440.0 * TAU) * 0.4
		sample_f += sin(t * 554.0 * TAU) * 0.3
		# Envelope: quick attack, sustain, quick release
		var env := 1.0
		if t < 0.02:
			env = t / 0.02
		elif t > duration - 0.05:
			env = (duration - t) / 0.05
		sample_f *= env
		var sample_i := clampi(int(sample_f * 16000.0), -32767, 32767)
		data.append(sample_i & 0xFF)
		data.append((sample_i >> 8) & 0xFF)

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = data
	_horn_player.stream = stream
