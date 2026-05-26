# scripts/regions/broken_ski_slope/screen_0_0_pine_wall.gd
# Pine Wall — Locked until quest_complete_pine_wall_unlock.
# Gates the Veiled Sister NPC behind the wall.
extends Node2D

signal pine_wall_unlocked

var is_unlocked: bool = false


func _ready() -> void:
	_check_unlock_state()


func _check_unlock_state() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		is_unlocked = dialogue_mgr.evaluate_condition("quest_complete_pine_wall_unlock")
	if is_unlocked:
		_open_wall()


func _open_wall() -> void:
	is_unlocked = true
	pine_wall_unlocked.emit()
	# Enable passage and show Veiled Sister
	var wall_blocker = get_node_or_null("WallBlocker")
	if wall_blocker:
		wall_blocker.queue_free()


func attempt_entry() -> bool:
	if not is_unlocked:
		_play_locked_message()
		return false
	return true


func _play_locked_message() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("pine_wall_locked")
