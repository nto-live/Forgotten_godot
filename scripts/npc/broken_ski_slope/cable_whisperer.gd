# scripts/npc/broken_ski_slope/cable_whisperer.gd
# Cable Whisperer — NPC at Gondola Graveyard (3,2).
# Drops Lift Cable generator part after Gondolier defeat.
extends "res://scripts/npc/npc_base.gd"

var has_given_part: bool = false


func _ready() -> void:
	npc_id = "cable_whisperer"
	npc_name = "Cable Whisperer"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()


func _fallback_interaction() -> void:
	if not has_given_part and _gondolier_defeated():
		_give_generator_part()


func _gondolier_defeated() -> bool:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		return dialogue_mgr.evaluate_condition("encounter_resolved_cracked_gondolier")
	return false


func _give_generator_part() -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item("LiftCableGeneratorPart")
		has_given_part = true
