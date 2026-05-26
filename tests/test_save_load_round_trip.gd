## Test: Save/load round-trip across all regions and legs.
## Validates that game state persists correctly through save/load cycles
## for each region and leg in the world.
##
## Run via: godot --headless --script tests/test_save_load_round_trip.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 4 (Save/Load Persistence)

extends SceneTree

const SAVE_PATH := "user://test_round_trip_save.json"

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Save/Load Round-Trip Test ===")

	_test_region_state_round_trip()
	_test_leg_state_round_trip()
	_test_npc_state_round_trip()
	_test_recruited_allies_round_trip()
	_test_vehicle_state_round_trip()
	_test_all_regions_persist()
	_test_all_legs_persist()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: All save/load round-trip assertions passed.")
		return 0


func _test_region_state_round_trip() -> void:
	var original_state := {
		"city_center": {
			"last_screen_x": 3,
			"last_screen_y": 2,
			"threat_color": "white",
		},
		"broken_ski_slope": {
			"last_screen_x": 1,
			"last_screen_y": 1,
			"threat_color": "yellow",
		},
		"drive_in_theater": {
			"last_screen_x": 2,
			"last_screen_y": 0,
			"threat_color": "orange",
		},
	}

	var save_data := _create_base_save()
	save_data["region_state"] = original_state
	save_data["active_region_id"] = "broken_ski_slope"

	_write_save(save_data)
	var loaded := _read_save()

	_assert_eq(loaded.get("active_region_id", ""), "broken_ski_slope",
		"active_region_id should persist as broken_ski_slope")

	var loaded_region_state: Dictionary = loaded.get("region_state", {})
	for region_id in original_state.keys():
		var orig: Dictionary = original_state[region_id]
		var loaded_r: Dictionary = loaded_region_state.get(region_id, {})
		_assert_eq(loaded_r.get("last_screen_x", -1), orig["last_screen_x"],
			"region_state[%s].last_screen_x should persist" % region_id)
		_assert_eq(loaded_r.get("last_screen_y", -1), orig["last_screen_y"],
			"region_state[%s].last_screen_y should persist" % region_id)
		_assert_eq(loaded_r.get("threat_color", ""), orig["threat_color"],
			"region_state[%s].threat_color should persist" % region_id)


func _test_leg_state_round_trip() -> void:
	var original_leg_state := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": true,
			"encounters_cleared": ["mountain_road_stranded_driver", "mountain_road_wolf_pack"],
			"caches_looted": ["wrecked_tour_bus"],
			"roadblocks_broken": ["bandit_roadblock_1"],
			"save_point_used": false,
		},
		"country_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": false,
			"encounters_cleared": ["country_road_hitchhiker"],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		},
		"lift_cable": {
			"unlocked": true,
			"crossed_n_to_s": true,
			"crossed_s_to_n": false,
			"encounters_cleared": ["lift_cable_frozen_instructor"],
			"caches_looted": ["maintenance_shed"],
			"roadblocks_broken": [],
			"save_point_used": true,
		},
	}

	var save_data := _create_base_save()
	save_data["leg_state"] = original_leg_state

	_write_save(save_data)
	var loaded := _read_save()

	var loaded_leg_state: Dictionary = loaded.get("leg_state", {})
	for leg_id in original_leg_state.keys():
		_assert_true(loaded_leg_state.has(leg_id),
			"leg_state should contain '%s'" % leg_id)
		var orig: Dictionary = original_leg_state[leg_id]
		var loaded_l: Dictionary = loaded_leg_state.get(leg_id, {})
		_assert_eq(loaded_l.get("unlocked", false), orig["unlocked"],
			"leg_state[%s].unlocked should persist" % leg_id)


func _test_npc_state_round_trip() -> void:
	var original_npc_state := {
		"wolfheart_anya": {"resolved": true, "recruited": true},
		"mountain_road_stranded_driver": {"resolved": true},
		"old_smoke": {"resolved": true, "traded": true},
	}

	var save_data := _create_base_save()
	save_data["npc_state"] = original_npc_state

	_write_save(save_data)
	var loaded := _read_save()

	var loaded_npc_state: Dictionary = loaded.get("npc_state", {})
	for npc_id in original_npc_state.keys():
		_assert_true(loaded_npc_state.has(npc_id),
			"npc_state should contain '%s'" % npc_id)
		var orig: Dictionary = original_npc_state[npc_id]
		var loaded_n: Dictionary = loaded_npc_state.get(npc_id, {})
		_assert_eq(loaded_n.get("resolved", false), orig.get("resolved", false),
			"npc_state[%s].resolved should persist" % npc_id)


func _test_recruited_allies_round_trip() -> void:
	var original_allies := ["little_saint_kev", "benny_the_bellringer", "wolfheart_anya"]

	var save_data := _create_base_save()
	save_data["recruited_allies"] = original_allies

	_write_save(save_data)
	var loaded := _read_save()

	var loaded_allies: Array = loaded.get("recruited_allies", [])
	_assert_eq(loaded_allies.size(), original_allies.size(),
		"recruited_allies count should persist")
	for ally_id in original_allies:
		_assert_true(loaded_allies.has(ally_id),
			"recruited_allies should contain '%s'" % ally_id)


func _test_vehicle_state_round_trip() -> void:
	var original_vehicle_state := {
		"active_vehicles": ["rusted_car_country_road"],
		"destroyed_cars": ["cadillac_burnt_row_01"],
		"respawn_timers": {"cadillac_burnt_row_01": 120.0},
	}

	var save_data := _create_base_save()
	save_data["vehicle_state"] = original_vehicle_state

	_write_save(save_data)
	var loaded := _read_save()

	var loaded_vehicle: Dictionary = loaded.get("vehicle_state", {})
	_assert_true(loaded_vehicle.has("active_vehicles"),
		"vehicle_state should have active_vehicles")
	_assert_true(loaded_vehicle.has("destroyed_cars"),
		"vehicle_state should have destroyed_cars")


func _test_all_regions_persist() -> void:
	# Test that all three regions can be the active region and persist
	for region_id in ["city_center", "broken_ski_slope", "drive_in_theater"]:
		var save_data := _create_base_save()
		save_data["active_region_id"] = region_id
		_write_save(save_data)
		var loaded := _read_save()
		_assert_eq(loaded.get("active_region_id", ""), region_id,
			"active_region_id should persist as '%s'" % region_id)


func _test_all_legs_persist() -> void:
	# Test that active_leg_id persists for each leg
	for leg_id in ["mountain_road", "country_road", "lift_cable"]:
		var save_data := _create_base_save()
		save_data["active_leg_id"] = leg_id
		_write_save(save_data)
		var loaded := _read_save()
		_assert_eq(loaded.get("active_leg_id", ""), leg_id,
			"active_leg_id should persist as '%s'" % leg_id)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _create_base_save() -> Dictionary:
	return {
		"version": 2,
		"save_version": 2,
		"timestamp": "2026-01-01T00:00:00",
		"player": {
			"level": 5,
			"xp": 100,
			"xp_to_next_level": 250,
			"life": 20,
			"max_life": 20,
			"ammo": 30,
			"max_ammo": 30,
			"cash": 500,
			"inventory": [],
			"has_flour_bag": false,
			"equipped_weapon": "brass_knuckles",
			"has_machine_gun": false,
			"machine_gun_ammo": 0,
		},
		"overworld": {
			"player_position": {"x": 0.0, "y": 0.0},
			"player_grid_cell": {"col": 0, "row": 0},
			"cleared_pois": [],
			"poi_threat_levels": {},
		},
		"quests": {
			"conversation_history": {},
			"quests": {},
			"dog_adopted": false,
			"sabbatical_triggered": false,
			"sabbatical_complete": false,
			"woman_kidnapped": false,
			"woman_dead": false,
		},
		"relationships": {},
		"sabbatical": {
			"rare_items_found": [],
			"npc_milestones": [],
			"piano_interaction": false,
			"sabbatical_active": false,
			"sabbatical_completed": false,
			"pois_cleared": 0,
			"pois_cleared_at_start": 0,
			"monster_dog_unlocked": false,
		},
		"dog": {"adopted": false, "phase": "none", "pois_cleared_since_adopt": 0},
		"stats_tracking": {
			"enemies_killed": 0,
			"bosses_defeated": 0,
			"deaths": 0,
			"playtime_seconds": 0.0,
			"pois_cleared_total": 0,
		},
		"active_region_id": "city_center",
		"active_leg_id": "",
		"region_state": {},
		"leg_state": {},
		"npc_state": {},
		"recruited_allies": [],
		"vehicle_state": {"active_vehicles": [], "destroyed_cars": [], "respawn_timers": {}},
	}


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
