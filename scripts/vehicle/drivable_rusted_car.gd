# scripts/vehicle/drivable_rusted_car.gd
# DrivableRustedCar — VehicleBase subclass with limited 3-hit durability and respawn.
# This vehicle is restricted to the Country Road leg only and is gated by the
# region_reached_drive_in_theater flag. It serves as a fast-travel option within
# the Country Road leg.
class_name DrivableRustedCar
extends VehicleBase

signal car_sputtered
signal car_broke_down

## Whether this car is restricted to the Country Road leg only.
@export var leg_restricted := true
## The leg this car is restricted to.
@export var restricted_leg_id := "country_road"

## Sputter warning threshold (durability at which the car starts sputtering).
const SPUTTER_THRESHOLD := 1

## Whether the car is currently sputtering (low durability warning).
var _is_sputtering := false

## Particle effect for exhaust/rust.
@onready var rust_particles: GPUParticles2D = $RustParticles


func _ready() -> void:
	# Rusted car has exactly 3 hits of durability
	max_durability = 3
	durability = max_durability

	# Slightly slower than base vehicle due to rust
	drive_speed = 220.0

	# Faster respawn since it's a leg-only vehicle
	respawn_time = 30.0

	super._ready()

	if rust_particles:
		rust_particles.emitting = false


func _physics_process(delta: float) -> void:
	# Check leg restriction before allowing movement
	if is_occupied and leg_restricted:
		if not _is_in_allowed_leg():
			# Force exit if player somehow left the leg
			exit_vehicle()
			return

	super._physics_process(delta)

	# Sputter effect when low on durability
	if is_occupied and not _is_destroyed:
		if durability <= SPUTTER_THRESHOLD and not _is_sputtering:
			_start_sputtering()
		elif durability > SPUTTER_THRESHOLD and _is_sputtering:
			_stop_sputtering()

		# Rust particles while driving
		if rust_particles and not rust_particles.emitting:
			rust_particles.emitting = true
	else:
		if rust_particles and rust_particles.emitting:
			rust_particles.emitting = false
		if _is_sputtering:
			_stop_sputtering()


## Override enter_vehicle to check leg restriction.
func enter_vehicle(player: Node2D) -> void:
	if leg_restricted and not _is_in_allowed_leg():
		# Show message that the car can't be used here
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("This rusted heap won't make it past the country road.")
		return

	super.enter_vehicle(player)


## Override take_damage to add sputter feedback.
func take_damage(amount: int = 1) -> void:
	super.take_damage(amount)

	if durability > 0 and durability <= SPUTTER_THRESHOLD:
		car_sputtered.emit()
		# Show warning
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("The car groans... one more hit and it's done.")


## Override _destroy to emit breakdown signal.
func _destroy() -> void:
	_stop_sputtering()
	car_broke_down.emit()

	if rust_particles:
		rust_particles.emitting = false

	super._destroy()


## Override _respawn to reset sputter state.
func _respawn() -> void:
	super._respawn()
	_is_sputtering = false


func _start_sputtering() -> void:
	_is_sputtering = true
	# Visual feedback: shake/modulate the sprite
	if sprite:
		var tween := create_tween()
		tween.set_loops()
		tween.tween_property(sprite, "offset:x", 2.0, 0.05)
		tween.tween_property(sprite, "offset:x", -2.0, 0.05)


func _stop_sputtering() -> void:
	_is_sputtering = false
	if sprite:
		sprite.offset.x = 0.0


## Check if the car is currently in its allowed leg.
func _is_in_allowed_leg() -> bool:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		return leg_mgr.current_leg_id == restricted_leg_id
	return true  # Allow if we can't check
