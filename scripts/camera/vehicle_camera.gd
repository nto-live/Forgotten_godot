# scripts/camera/vehicle_camera.gd
# VehicleCamera — Handles camera zoom transitions when entering/exiting vehicles.
# Zooms out when driving, zoom level scales with vehicle speed.
class_name VehicleCamera
extends Node

## Normal zoom level (on foot).
@export var normal_zoom := Vector2(1.0, 1.0)

## Zoomed-out level when driving at low speed.
@export var driving_zoom_min := Vector2(0.75, 0.75)

## Zoomed-out level when driving at max speed.
@export var driving_zoom_max := Vector2(0.55, 0.55)

## Smooth transition speed for zoom lerp.
@export var zoom_lerp_speed: float = 3.0

## Reference to the camera being controlled.
var camera: Camera2D = null

## Reference to the current vehicle (null if not driving).
var current_vehicle: VehicleBase = null

## Target zoom level.
var _target_zoom := Vector2(1.0, 1.0)

## Whether we are currently in vehicle mode.
var _in_vehicle: bool = false


func _ready() -> void:
	# Try to find the camera in the scene
	_find_camera()


func _process(delta: float) -> void:
	if not camera:
		_find_camera()
		if not camera:
			return

	if _in_vehicle and current_vehicle and current_vehicle.is_occupied:
		# Calculate zoom based on vehicle speed
		var speed_ratio := 0.0
		if current_vehicle is DrivableCadillac:
			var cadillac := current_vehicle as DrivableCadillac
			speed_ratio = clampf(abs(cadillac.current_speed) / cadillac.max_speed, 0.0, 1.0)
		else:
			speed_ratio = clampf(current_vehicle.velocity.length() / current_vehicle.drive_speed, 0.0, 1.0)

		_target_zoom = driving_zoom_min.lerp(driving_zoom_max, speed_ratio)
	elif _in_vehicle:
		# Vehicle exited, return to normal
		_target_zoom = normal_zoom
		_in_vehicle = false
		current_vehicle = null

	# Smooth lerp toward target zoom
	camera.zoom = camera.zoom.lerp(_target_zoom, zoom_lerp_speed * delta)


## Called when the player enters a vehicle.
func on_vehicle_entered(vehicle: VehicleBase) -> void:
	current_vehicle = vehicle
	_in_vehicle = true


## Called when the player exits a vehicle.
func on_vehicle_exited() -> void:
	_target_zoom = normal_zoom
	_in_vehicle = false
	current_vehicle = null


## Find the active camera in the scene tree.
func _find_camera() -> void:
	# Check if there's a CameraManager
	var cam_nodes := get_tree().get_nodes_in_group("camera")
	if cam_nodes.size() > 0 and cam_nodes[0] is Camera2D:
		camera = cam_nodes[0] as Camera2D
		return

	# Try to find any Camera2D that is current
	var viewport := get_viewport()
	if viewport:
		camera = viewport.get_camera_2d()
