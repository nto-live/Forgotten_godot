# scripts/pois/train_signal_tower.gd
# Climbable train signal tower POI for the Country Road leg.
# When the player climbs the tower, a session flag is set that allows them
# to skip the train crossing wait for the remainder of the session.
class_name TrainSignalTower
extends Node2D

signal tower_climbed

const POI_ID := "train_signal_tower"
const SESSION_FLAG := "train_signal_tower_climbed"

@export var interaction_range := 24.0
## Time it takes to climb the tower (seconds).
@export var climb_duration := 1.5

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _player_in_range := false
var _is_climbing := false
var _has_been_climbed := false


func _ready() -> void:
	# Check if already climbed this session
	_has_been_climbed = _check_session_flag()

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer

	_update_visual()


func _process(_delta: float) -> void:
	if not _player_in_range or _is_climbing:
		return
	if Input.is_action_just_pressed("interact"):
		_start_climb()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = false


func _start_climb() -> void:
	if _has_been_climbed:
		# Already climbed — show a message
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("You've already signaled the tower. The train will skip this crossing.")
		return

	_is_climbing = true

	# Brief climb animation delay
	await get_tree().create_timer(climb_duration).timeout

	_is_climbing = false
	_has_been_climbed = true

	# Set the session flag
	_set_session_flag()

	_update_visual()
	tower_climbed.emit()

	# Show confirmation message
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("You signal the tower. The train crossing ahead will stay clear.")


func _set_session_flag() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("set_session_flag"):
		game_mgr.set_session_flag(SESSION_FLAG)
	else:
		# Fallback: use DialogueManager effect
		var dialogue_mgr = get_node_or_null("/root/DialogueManager")
		if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
			dialogue_mgr.apply_effect("set_flag_" + SESSION_FLAG)


func _check_session_flag() -> bool:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("has_session_flag"):
		return game_mgr.has_session_flag(SESSION_FLAG)

	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		return dialogue_mgr.evaluate_condition(SESSION_FLAG)

	return false


func _update_visual() -> void:
	if sprite:
		if _has_been_climbed:
			sprite.modulate = Color(0.7, 1.0, 0.7, 1.0)  # Green tint = active
		else:
			sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
