class_name CameraManager
extends Camera2D
## Manages camera behavior for overworld and side-scroller modes.
## In overworld mode, camera is locked to screen bounds (screen-based navigation).
## In side-scroller mode, camera follows player with smooth scrolling.

enum CameraMode { OVERWORLD, SIDE_SCROLLER }

@export var smoothing_speed := 5.0
@export var overworld_zoom := Vector2(1, 1)  # 1:1 for 320x240 native
@export var sidescroller_zoom := Vector2(1, 1)

var current_mode: CameraMode = CameraMode.OVERWORLD
var target: Node2D


func _ready() -> void:
	position_smoothing_enabled = true
	position_smoothing_speed = smoothing_speed


func _process(_delta: float) -> void:
	if current_mode == CameraMode.SIDE_SCROLLER and target and is_instance_valid(target):
		global_position = target.global_position


func set_mode(mode: CameraMode, follow_target: Node2D = null) -> void:
	current_mode = mode
	if follow_target:
		target = follow_target
	
	match mode:
		CameraMode.OVERWORLD:
			zoom = overworld_zoom
			# In overworld, limits are set by overworld_scene.gd per screen
			position_smoothing_enabled = true
			position_smoothing_speed = 8.0
		CameraMode.SIDE_SCROLLER:
			zoom = sidescroller_zoom
			position_smoothing_enabled = true
			position_smoothing_speed = smoothing_speed
