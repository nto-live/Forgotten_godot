# scripts/regions/broken_ski_slope/reward_effects.gd
# Reward Effects — Wires all boss and encounter rewards for the Broken Ski Slope.
# Dispatches items and quest flags through standard channels.
extends Node

## Boss reward mapping:
## - Frostbitten Concierge → give_item_lodge_spare_battery
## - Spotter Mags → give_item_sniper_rifle
## - Cracked Gondolier → give_item_lift_cable_generator_part (via Cable Whisperer)
## - Brother Kalvin → give_item_avalanche_talisman + quest_complete_hermit_chapel
## - Frost Crawler → give_item_warmth_amulet + arm_crevasse_lila_rescue
## - The Avalanche → set_region_threat_white_broken_ski_slope + quest_start_pine_wall


func _ready() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_signal("effect_applied"):
		dialogue_mgr.effect_applied.connect(_on_effect_applied)


func _on_effect_applied(effect_name: String) -> void:
	match effect_name:
		"give_item_lodge_spare_battery":
			_give_item("LodgeSpareBattery")
		"give_item_sniper_rifle":
			_give_item("SniperRifle")
		"give_item_lift_cable_generator_part":
			_give_item("LiftCableGeneratorPart")
		"give_item_avalanche_talisman":
			_give_item("AvalancheTalisman")
		"give_item_warmth_amulet":
			_give_item("WarmthAmulet")
		"set_region_threat_white_broken_ski_slope":
			_set_region_threat_white()
		"quest_complete_hermit_chapel":
			_complete_quest("hermit_chapel")
		"quest_start_pine_wall":
			_start_quest("pine_wall_unlock")


func _give_item(item_id: String) -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item(item_id)


func _set_region_threat_white() -> void:
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and region_mgr.has_method("set_threat_color"):
		region_mgr.set_threat_color("broken_ski_slope", "white")


func _complete_quest(quest_id: String) -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("complete_quest"):
		game_mgr.complete_quest(quest_id)


func _start_quest(quest_id: String) -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("start_quest"):
		game_mgr.start_quest(quest_id)
