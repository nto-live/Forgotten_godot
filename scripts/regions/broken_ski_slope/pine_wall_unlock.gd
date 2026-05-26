# scripts/regions/broken_ski_slope/pine_wall_unlock.gd
# Pine Wall Unlock — Cutscene and Veiled Sister appearance wiring.
# Triggered when quest_complete_pine_wall_unlock is set (after Avalanche defeat).
extends Node

signal pine_wall_opened
signal veiled_sister_appeared


func _ready() -> void:
	# Listen for the Avalanche defeat to trigger Pine Wall unlock
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_signal("effect_applied"):
		dialogue_mgr.effect_applied.connect(_on_effect_applied)


func _on_effect_applied(effect_name: String) -> void:
	if effect_name == "quest_start_pine_wall":
		_begin_pine_wall_unlock()


func _begin_pine_wall_unlock() -> void:
	# Play cutscene showing the wall crumbling
	pine_wall_opened.emit()
	# After cutscene, make Veiled Sister visible
	_reveal_veiled_sister()


func _reveal_veiled_sister() -> void:
	veiled_sister_appeared.emit()
	# The Veiled Sister's own script checks the condition on _ready
	# This signal is for any listeners that need to react immediately
