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
	
	velocity = input * move_speed
	move_and_slide()
	
	_update_animations(input)
	
	# Pause handled by PauseMenu autoload


func _update_animations(input: Vector2) -> void:
	if not anim_player:
		return
	
	if input.length() > 0.1:
		if abs(input.x) > abs(input.y):
			_play_anim("walk_side")
			sprite.flip_h = input.x < 0
		elif input.y < 0:
			_play_anim("walk_up")
		else:
			_play_anim("walk_down")
	else:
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
