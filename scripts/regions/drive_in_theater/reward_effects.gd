# scripts/regions/drive_in_theater/reward_effects.gd
# Reward Effects — Wires all boss and encounter rewards for the Drive-In Theater.
# Dispatches items, currency, and quest flags through standard channels.
extends Node

## Boss reward mapping:
## - The Manager → give_item_drive_in_master_key
## - The Projectionist → give_item_lost_film_reel + arm_country_road_managers_daughter
## - Bouncer Bryn → give_currency_ticket_stubs_50
## - The Pipe Bandit → give_item_drainage_map
## - The Reel King → set_region_threat_white_drive_in_theater + spotlight off + drivable Cadillac


func _ready() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_signal("effect_applied"):
		dialogue_mgr.effect_applied.connect(_on_effect_applied)


func _on_effect_applied(effect_name: String) -> void:
	match effect_name:
		"give_item_drive_in_master_key":
			_give_item("DriveInMasterKey")
		"give_item_lost_film_reel":
			_give_item("LostFilmReel")
		"give_item_drainage_map":
			_give_item("DrainageMap")
		"give_item_lift_cable_projector_motor":
			_give_item("LiftCableProjectorMotor")
		"give_currency_ticket_stubs_50":
			_give_ticket_stubs(50)
		"arm_country_road_managers_daughter":
			_arm_encounter("country_road_managers_daughter")
		"set_region_threat_white_drive_in_theater":
			_set_region_threat_white()
		"drive_in_old_smoke_trade":
			_resolve_old_smoke_trade()


func _give_item(item_id: String) -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item(item_id)


func _give_ticket_stubs(amount: int) -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_ticket_stubs"):
		player_stats.add_ticket_stubs(amount)


func _arm_encounter(encounter_id: String) -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("set_flag"):
		game_mgr.set_flag("encounter_armed_" + encounter_id, true)


func _set_region_threat_white() -> void:
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and region_mgr.has_method("set_threat_color"):
		region_mgr.set_threat_color("drive_in_theater", "white")


func _resolve_old_smoke_trade() -> void:
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved("old_smoke")
	_give_ticket_stubs(25)
