# scripts/pois/snowed_in_lift_station.gd
# Snowed-in Lift Station shortcut POI for the Mountain Road leg.
# A shortcut gated by the `region_cleared_broken_ski_slope` condition.
# When the condition is met, the player can use this to skip ahead in the leg.
class_name SnowedInLiftStation
extends Node2D

signal shortcut_used

const POI_ID := "snowed_in_lift_station"
const UNLOCK_CONDITION := "region_cleared_broken_ski_slope"

@export var interaction_range := 24.0
## The position to teleport the player to when using the shortcut.
@export var shortcut_destination := Vector2(4200, 300)

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _player_in_range := false
var _is_unlocked := false


func _ready() -> void:
	# Evaluate unlock condition
	_is_unlocked = _check_unlock()

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer

	# Update visual based on lock state
	_update_visual()


func _process(_delta: float) -> void:
	if not _player_in_range:
		return
	if Input.is_action_just_pressed("interact"):
		_interact()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = false


func _interact() -> void:
	# Re-check unlock in case condition changed during gameplay
	_is_unlocked = _check_unlock()

	if not _is_unlocked:
		# Show locked message
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("The lift station is buried in snow. It looks like it could be cleared once the ski slope is safe.")
		return

	# Use the shortcut — teleport the player
	var tree := get_tree()
	var players := tree.get_nodes_in_group("player")
	if players.size() > 0:
		var player: Node2D = players[0]
		player.global_position = shortcut_destination
		shortcut_used.emit()


func _check_unlock() -> bool:
	# Delegate to DialogueManager's condition evaluator
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		return dialogue_mgr.evaluate_condition(UNLOCK_CONDITION)
	return false


func _update_visual() -> void:
	if sprite:
		if _is_unlocked:
			sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			sprite.modulate = Color(0.6, 0.6, 0.7, 0.8)
