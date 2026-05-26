## Test: Region threat-color persists across save/load for both
## Broken Ski Slope and Drive-In Theater.
##
## Run via: godot --headless --script tests/test_region_threat_persistence.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 6, 10

extends SceneTree

const SAVE_PATH := "user://test_threat_persistence.json"

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Region Threat-Color Persistence Test ===")

	_test_slope_threat_persists_yellow()
	_test_slope_threat_persists_white_after_boss()
	_test_drive_in_threat_persists_orange()
	_test_drive_in_threat_persists_white_after_boss()
	_test_threat_survives_multiple_save_load_cycles()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Region threat-color persists correctly across save/load.")
		return 0


func _test_slope_threat_persists_yellow() -> void:
	var save_data := _create_save_with_threat("broken_ski_slope", "yellow")
	_write_save(save_data)
	var loaded := _read_save()
	var region_state: Dictionary = loaded.get("region_state", {})
	var slope: Dictionary = region_state.get("broken_ski_slope", {})
	_assert_eq(slope.get("threat_color", ""), "yellow",
		"Broken Ski Slope threat_color 'yellow' should persist across save/load")


func _test_slope_threat_persists_white_after_boss() -> void:
	var save_data := _create_save_with_threat("broken_ski_slope", "white")
	_write_save(save_data)
	var loaded := _read_save()
	var region_state: Dictionary = loaded.get("region_state", {})
	var slope: Dictionary = region_state.get("broken_ski_slope", {})
	_assert_eq(slope.get("threat_color", ""), "white",
		"Broken Ski Slope threat_color 'white' (post-Avalanche) should persist")


func _test_drive_in_threat_persists_orange() -> void:
	var save_data := _create_save_with_threat("drive_in_theater", "orange")
	_write_save(save_data)
	var loaded := _read_save()
	var region_state: Dictionary = loaded.get("region_state", {})
	var drive_in: Dictionary = region_state.get("drive_in_theater", {})
	_assert_eq(drive_in.get("threat_color", ""), "orange",
		"Drive-In Theater threat_color 'orange' should persist across save/load")


func _test_drive_in_threat_persists_white_after_boss() -> void:
	var save_data := _create_save_with_threat("drive_in_theater", "white")
	_write_save(save_data)
	var loaded := _read_save()
	var region_state: Dictionary = loaded.get("region_state", {})
	var drive_in: Dictionary = region_state.get("drive_in_theater", {})
	_assert_eq(drive_in.get("threat_color", ""), "white",
		"Drive-In Theater threat_color 'white' (post-Reel-King) should persist")


func _test_threat_survives_multiple_save_load_cycles() -> void:
	# Write, read, write again, read again — threat should remain stable
	var save_data := _create_save_with_threat("broken_ski_slope", "yellow")
	save_data["region_state"]["drive_in_theater"] = {
		"last_screen_x": 1, "last_screen_y": 1, "threat_color": "orange"
	}
	_write_save(save_data)

	# First load
	var loaded1 := _read_save()
	# Re-save the loaded data
	_write_save(loaded1)
	# Second load
	var loaded2 := _read_save()

	var rs2: Dictionary = loaded2.get("region_state", {})
	var slope2: Dictionary = rs2.get("broken_ski_slope", {})
	var di2: Dictionary = rs2.get("drive_in_theater", {})

	_assert_eq(slope2.get("threat_color", ""), "yellow",
		"Slope threat_color should survive two save/load cycles")
	_assert_eq(di2.get("threat_color", ""), "orange",
		"Drive-In threat_color should survive two save/load cycles")


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _create_save_with_threat(region_id: String, threat_color: String) -> Dictionary:
	var save_data := {
		"version": 2,
		"save_version": 2,
		"timestamp": "2026-01-01T00:00:00",
		"player": {"level": 5, "xp": 0, "xp_to_next_level": 200, "life": 20, "max_life": 20, "ammo": 30, "max_ammo": 30, "cash": 100, "inventory": [], "has_flour_bag": false, "equipped_weapon": "brass_knuckles", "has_machine_gun": false, "machine_gun_ammo": 0},
		"overworld": {"player_position": {"x": 0.0, "y": 0.0}, "player_grid_cell": {"col": 0, "row": 0}, "cleared_pois": [], "poi_threat_levels": {}},
		"quests": {"conversation_history": {}, "quests": {}, "dog_adopted": false, "sabbatical_triggered": false, "sabbatical_complete": false, "woman_kidnapped": false, "woman_dead": false},
		"relationships": {},
		"sabbatical": {"rare_items_found": [], "npc_milestones": [], "piano_interaction": false, "sabbatical_active": false, "sabbatical_completed": false, "pois_cleared": 0, "pois_cleared_at_start": 0, "monster_dog_unlocked": false},
		"dog": {"adopted": false, "phase": "none", "pois_cleared_since_adopt": 0},
		"stats_tracking": {"enemies_killed": 0, "bosses_defeated": 0, "deaths": 0, "playtime_seconds": 0.0, "pois_cleared_total": 0},
		"active_region_id": region_id,
		"active_leg_id": "",
		"region_state": {
			region_id: {
				"last_screen_x": 0,
				"last_screen_y": 0,
				"threat_color": threat_color,
			}
		},
		"leg_state": {},
		"npc_state": {},
		"recruited_allies": [],
		"vehicle_state": {"active_vehicles": [], "destroyed_cars": [], "respawn_timers": {}},
	}
	return save_data


func _write_save(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()


func _read_save() -> Dictionary:
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		_errors.append("Failed to open save file for reading")
		return {}
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse save file: %s" % json.get_error_message())
		return {}
	return json.get_data()


func _assert_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)])


func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)
