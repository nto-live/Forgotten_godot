# scripts/regions/broken_ski_slope/screen_2_1_frozen_chairlift.gd
# Frozen Chairlift — Fast-travel link to (2,0) Summit Lifthouse.
# Requires Tilt's chairlift ticket (consumed per ride).
extends Node2D

signal chairlift_used

const DESTINATION_SCREEN := Vector2i(2, 0)
const TICKET_ITEM := "ChairliftTicket"

@onready var chairlift_trigger: Area2D = $ChairliftTrigger


func _ready() -> void:
	if chairlift_trigger:
		chairlift_trigger.body_entered.connect(_on_chairlift_entered)


func _on_chairlift_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_attempt_fast_travel()


func _attempt_fast_travel() -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("has_item"):
		if player_stats.has_item(TICKET_ITEM):
			_consume_ticket_and_travel()
		else:
			_show_no_ticket_message()
	else:
		_show_no_ticket_message()


func _consume_ticket_and_travel() -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("remove_item"):
		player_stats.remove_item(TICKET_ITEM)

	chairlift_used.emit()

	# Teleport player to Summit Lifthouse screen
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and region_mgr.has_method("navigate_to_screen"):
		region_mgr.navigate_to_screen(DESTINATION_SCREEN.x, DESTINATION_SCREEN.y)


func _show_no_ticket_message() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("chairlift_no_ticket")
