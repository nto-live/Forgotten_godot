class_name ParkCat
extends CharacterBody2D
## A rescued cat that idles in the park with random behaviors:
## sitting, grooming, or wandering within bounds.

enum CatState { SITTING, GROOMING, WANDERING }

@export var wander_speed := 20.0
@export var min_behavior_time := 3.0
@export var max_behavior_time := 8.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var _cat_id: String = ""
var _current_state: CatState = CatState.SITTING
var _behavior_timer := 0.0
var _wander_bounds: Rect2 = Rect2(0, 0, 320, 240)
var _wander_direction: Vector2 = Vector2.ZERO


func _ready() -> void:
	_pick_new_behavior()


func _physics_process(delta: float) -> void:
	_behavior_timer -= delta

	if _behavior_timer <= 0.0:
		_pick_new_behavior()
		return

	if _current_state == CatState.WANDERING:
		_wander(delta)


## Sets the cat's unique ID.
func set_cat_id(id: String) -> void:
	_cat_id = id


## Sets the wander bounds for this cat.
func set_wander_bounds(bounds: Rect2) -> void:
	_wander_bounds = bounds


## Picks a random behavior and resets the timer.
func _pick_new_behavior() -> void:
	_behavior_timer = randf_range(min_behavior_time, max_behavior_time)

	var roll := randi() % 3
	match roll:
		0:
			_current_state = CatState.SITTING
			velocity = Vector2.ZERO
			if animation_player and animation_player.has_animation("sitting"):
				animation_player.play("sitting")
		1:
			_current_state = CatState.GROOMING
			velocity = Vector2.ZERO
			if animation_player and animation_player.has_animation("grooming"):
				animation_player.play("grooming")
		2:
			_current_state = CatState.WANDERING
			_wander_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
			if animation_player and animation_player.has_animation("wandering"):
				animation_player.play("wandering")


## Moves the cat in the wander direction, staying within bounds.
func _wander(_delta: float) -> void:
	velocity = _wander_direction * wander_speed

	# Keep within bounds
	var next_pos := global_position + velocity * _delta
	if not _wander_bounds.has_point(next_pos):
		_wander_direction = -_wander_direction
		velocity = _wander_direction * wander_speed

	if sprite:
		sprite.flip_h = velocity.x < 0

	move_and_slide()
