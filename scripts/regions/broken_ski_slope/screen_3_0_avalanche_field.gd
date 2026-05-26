# scripts/regions/broken_ski_slope/screen_3_0_avalanche_field.gd
# Avalanche Field — Region boss arena. Lethal without ITEM_AVALANCHE_TALISMAN.
# Entry gate cutscene plays if talisman is missing.
extends Node2D

const BOSS_SCENE := "res://scenes/levels/broken_ski_slope/avalanche_field.tscn"

@onready var entry_gate: Area2D = $EntryGate


func _ready() -> void:
	if entry_gate:
		entry_gate.body_entered.connect(_on_entry_gate_entered)


func _on_entry_gate_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_check_talisman_and_enter()


func _check_talisman_and_enter() -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("has_item"):
		if player_stats.has_item("AvalancheTalisman"):
			_enter_boss_arena()
		else:
			_play_lethal_warning()
	else:
		_play_lethal_warning()


func _enter_boss_arena() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(BOSS_SCENE, "avalanche_field")


func _play_lethal_warning() -> void:
	# Play gate cutscene and return player to (3,1)
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("avalanche_field_no_talisman")
