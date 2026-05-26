# scripts/npc/drive_in_theater/pop_cart_kid.gd
# Pop-Cart Kid — Mobile ShopkeeperNPC, accepts both currencies.
# Schedule: (1,1) morning/afternoon, (1,2) evening/night.
extends "res://scripts/npc/shopkeeper_npc.gd"

const SCHEDULE := [
	{"screen_x": 1, "screen_y": 1, "time_window": "morning"},
	{"screen_x": 1, "screen_y": 1, "time_window": "afternoon"},
	{"screen_x": 1, "screen_y": 2, "time_window": "evening"},
	{"screen_x": 1, "screen_y": 2, "time_window": "night"},
]

var current_screen_x: int = 1
var current_screen_y: int = 1


func _ready() -> void:
	npc_id = "pop_cart_kid"
	npc_name = "Pop-Cart Kid"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper", "Mobile"]
	accepted_currency = "both"
	super._ready()
	_update_position_for_time()


func _update_position_for_time() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("get_time_of_day"):
		var time_of_day: String = game_mgr.get_time_of_day()
		for entry in SCHEDULE:
			if entry["time_window"] == time_of_day:
				current_screen_x = entry["screen_x"]
				current_screen_y = entry["screen_y"]
				break
