# scripts/hazards/train_crossing.gd
# Train at level crossing hazard for the Country Road leg.
# An animated Node2D that blocks the center of the leg until the train cycle clears.
# The train arrives periodically, blocks passage, then departs after a set duration.
# Players can skip the wait by climbing the train signal tower (sets session flag).
class_name TrainCrossing
extends Node2D

signal train_arriving
signal train_blocking
signal train_departing
signal train_cleared

## Duration the train blocks the crossing (seconds).
@export var block_duration := 6.0
## Time between train arrivals (seconds).
@export var cycle_interval := 15.0
## Time for the train to arrive/depart (animation duration).
@export var transition_duration := 2.0
## Session flag that skips the train wait (set by signal tower).
@export var skip_flag := "train_signal_tower_climbed"

@onready var barrier_body: StaticBody2D = $BarrierBody
@onready var train_sprite: Sprite2D = $TrainSprite
@onready var warning_light: Sprite2D = $WarningLight

enum State { CLEAR, ARRIVING, BLOCKING, DEPARTING }
var _state: State = State.CLEAR
var _timer := 0.0
var _skip_active := false


func _ready() -> void:
	_set_state(State.CLEAR)
	_timer = cycle_interval

	# Check if the skip flag is already set
	_skip_active = _check_skip_flag()


func _physics_process(delta: float) -> void:
	# Re-check skip flag periodically (in case player climbs tower mid-leg)
	if not _skip_active:
		_skip_active = _check_skip_flag()

	# If skip is active, keep the crossing permanently clear
	if _skip_active:
		if _state != State.CLEAR:
			_set_state(State.CLEAR)
		return

	_timer -= delta

	match _state:
		State.CLEAR:
			if _timer <= 0.0:
				_set_state(State.ARRIVING)
				_timer = transition_duration
		State.ARRIVING:
			if _timer <= 0.0:
				_set_state(State.BLOCKING)
				_timer = block_duration
		State.BLOCKING:
			if _timer <= 0.0:
				_set_state(State.DEPARTING)
				_timer = transition_duration
		State.DEPARTING:
			if _timer <= 0.0:
				_set_state(State.CLEAR)
				_timer = cycle_interval


func _set_state(new_state: State) -> void:
	_state = new_state

	match _state:
		State.CLEAR:
			_set_barrier_active(false)
			if train_sprite:
				train_sprite.visible = false
			if warning_light:
				warning_light.modulate = Color(0.3, 0.3, 0.3, 1.0)
			train_cleared.emit()
		State.ARRIVING:
			if warning_light:
				warning_light.modulate = Color(1.0, 0.2, 0.0, 1.0)
			train_arriving.emit()
		State.BLOCKING:
			_set_barrier_active(true)
			if train_sprite:
				train_sprite.visible = true
			train_blocking.emit()
		State.DEPARTING:
			if train_sprite:
				train_sprite.visible = true
			train_departing.emit()


func _set_barrier_active(active: bool) -> void:
	if barrier_body:
		for child in barrier_body.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", not active)


func _check_skip_flag() -> bool:
	# Check session flags via GameManager
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("has_session_flag"):
		return game_mgr.has_session_flag(skip_flag)

	# Fallback: check DialogueManager conditions
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		return dialogue_mgr.evaluate_condition(skip_flag)

	return false
