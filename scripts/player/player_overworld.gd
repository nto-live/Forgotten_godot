class_name PlayerOverworld
extends CharacterBody2D
## Top-down overworld controller for Charlie.
## Moves freely within the current screen. Screen transitions handled by overworld_scene.gd.

@export var move_speed := 64.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var stats: PlayerStats = $PlayerStats

var facing_direction := Vector2.DOWN
var input_locked := false  # Locked during screen transitions


func _ready() -> void:
	add_to_group("player")
	GameManager.player_stats = stats


func _physics_process(_delta: float) -> void:
	if GameManager.is_paused or input_locked:
		return
	
	var input := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	
	if input.length() > 0:
		input = input.normalized()
		facing_direction = input
	
	# Use SpeedController if available, otherwise use base move_speed
	var speed_ctrl := get_node_or_null("SpeedController") as SpeedController
	var current_speed := move_speed
	if speed_ctrl:
		current_speed = speed_ctrl.get_final_speed()
	
	velocity = input * current_speed
	move_and_slide()
	
	var is_running := speed_ctrl.is_running if speed_ctrl else false
	_update_animations(input, is_running)
	
	# Pause handled by PauseMenu autoload


func _update_animations(input: Vector2, is_running: bool = false) -> void:
	if not anim_player:
		return
	
	if input.length() > 0.1:
		var anim_prefix := "run" if is_running else "walk"
		# Determine direction suffix
		var dir_suffix := ""
		if abs(input.x) > abs(input.y):
			dir_suffix = "_side"
			sprite.flip_h = input.x < 0
		elif input.y < 0:
			dir_suffix = "_up"
		else:
			dir_suffix = "_down"
		
		var target_anim := anim_prefix + dir_suffix
		# Graceful fallback: if run animation doesn't exist, use walk with speed_scale
		if is_running and not anim_player.has_animation(target_anim):
			target_anim = "walk" + dir_suffix
			anim_player.speed_scale = 1.5
		else:
			anim_player.speed_scale = 1.0
		
		_play_anim(target_anim)
	else:
		anim_player.speed_scale = 1.0
		_play_anim("idle")


func _play_anim(anim_name: String) -> void:
	if anim_player.has_animation(anim_name):
		anim_player.play(anim_name)


func lock_input() -> void:
	input_locked = true
	velocity = Vector2.ZERO


func unlock_input() -> void:
	input_locked = false


## Called by VehicleBase when entering/exiting a vehicle.
func set_vehicle_mode(active: bool) -> void:
	if active:
		input_locked = true
		velocity = Vector2.ZERO
		visible = false
		set_physics_process(false)
	else:
		input_locked = false
		visible = true
		set_physics_process(true)
