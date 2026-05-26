# scripts/npc/broken_ski_slope/two_pole_pete.gd
# Two-Pole Pete — Trainer NPC at Slope Mid (1,1).
# Teaches dodge timing; applies a permanent passive buff.
extends "res://scripts/npc/npc_base.gd"

signal training_complete

var has_trained_player: bool = false


func _ready() -> void:
	npc_id = "two_pole_pete"
	npc_name = "Two-Pole Pete"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Trainer"]
	super._ready()


func _fallback_interaction() -> void:
	if not has_trained_player:
		_start_training()


func _start_training() -> void:
	# Training dialogue and minigame handled by DialogueManager
	pass


func complete_training() -> void:
	has_trained_player = true
	training_complete.emit()
	# Apply permanent dodge timing buff
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_buff"):
		player_stats.add_buff("dodge_timing_mastery")
