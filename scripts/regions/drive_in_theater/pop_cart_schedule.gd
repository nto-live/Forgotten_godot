# scripts/regions/drive_in_theater/pop_cart_schedule.gd
# Pop Cart Kid Mobile Schedule — Deterministic toggle between (1,1) and (1,2).
# Morning/Afternoon: Concession Stand (1,1)
# Evening/Night: Car Lot Center (1,2)
extends Node

const NPC_ID := "pop_cart_kid"

const SCHEDULE := [
	{"screen_x": 1, "screen_y": 1, "time_window": "morning"},
	{"screen_x": 1, "screen_y": 1, "time_window": "afternoon"},
	{"screen_x": 1, "screen_y": 2, "time_window": "evening"},
	{"screen_x": 1, "screen_y": 2, "time_window": "night"},
]


func get_current_screen() -> Dictionary:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("get_time_of_day"):
		var time_of_day: String = game_mgr.get_time_of_day()
		for entry in SCHEDULE:
			if entry["time_window"] == time_of_day:
				return {"screen_x": entry["screen_x"], "screen_y": entry["screen_y"]}
	# Default to concession stand
	return {"screen_x": 1, "screen_y": 1}


func is_on_screen(screen_x: int, screen_y: int) -> bool:
	var current := get_current_screen()
	return current["screen_x"] == screen_x and current["screen_y"] == screen_y
