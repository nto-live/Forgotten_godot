# scripts/npc/broken_ski_slope/veiled_sister.gd
# Veiled Sister — Gated NPC at Pine Wall (0,0).
# Only appears after quest_complete_pine_wall_unlock.
# Dialogue branches based on whether Lila was rescued.
extends "res://scripts/npc/npc_base.gd"

var is_visible_to_player: bool = false


func _ready() -> void:
	npc_id = "veiled_sister"
	npc_name = "Veiled Sister"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
	_check_visibility()


func _check_visibility() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		is_visible_to_player = dialogue_mgr.evaluate_condition("quest_complete_pine_wall_unlock")
	visible = is_visible_to_player
	if interaction_area:
		interaction_area.monitoring = is_visible_to_player
