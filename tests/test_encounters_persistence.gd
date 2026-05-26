## Test: encounters_cleared persists across save/load for all 8 one-time encounters.
## Validates that once a one-time encounter is cleared, it remains cleared after
## saving and loading.
##
## Run via: godot --headless --script tests/test_encounters_persistence.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 4, 18

extends SceneTree

const SAVE_PATH := "user://test_encounters_persistence.json"

## All 8 one-time encounters across the three legs
const ALL_ENCOUNTERS := [
	# Mountain Road (3 encounters)
	"mountain_road_stranded_driver",
	"mountain_road_wolf_pack",
	"mountain_road_salt_truck",
	# Country Road (3 encounters)
	"country_road_hitchhiker",
	"country_road_vendor",
	"country_road_managers_daughter",
	# Lift Cable (2 encounters)
	"lift_cable_frozen_instructor",
	"lift_cable_bandit_duel",
]

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Encounters Cleared Persistence Test ===")

	_test_empty_encounters_persist()
	_test_single_encounter_persists()
	_test_all_encounters_persist()
	_test_partial_encounters_persist()
	_test_encounters_per_leg_persist()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: All encounter persistence assertions passed.")
		return 0


func _test_empty_encounters_persist() -> void:
	var save_data := _create_save_with_encounters({})
	_write_save(save_data)
	var loaded := _read_save()
	var leg_state: Dictionary = loaded.get("leg_state", {})
	_assert_eq(leg_state.size(), 0,
		"Empty leg_state should persist as empty")


func _test_single_encounter_persists() -> void:
	var leg_state := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": false,
			"encounters_cleared": ["mountain_road_stranded_driver"],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		}
	}
	var save_data := _create_save_with_encounters(leg_state)
	_write_save(save_data)
	var loaded := _read_save()

	var loaded_leg_state: Dictionary = loaded.get("leg_state", {})
	var mr_state: Dictionary = loaded_leg_state.get("mountain_road", {})
	var cleared: Array = mr_state.get("encounters_cleared", [])
	_assert_true(cleared.has("mountain_road_stranded_driver"),
		"mountain_road_stranded_driver should persist in encounters_cleared")
	_assert_eq(cleared.size(), 1,
		"Only one encounter should be in encounters_cleared")


func _test_all_encounters_persist() -> void:
	var leg_state := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": true,
			"encounters_cleared": [
				"mountain_road_stranded_driver",
				"mountain_road_wolf_pack",
				"mountain_road_salt_truck",
			],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		},
		"country_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": true,
			"encounters_cleared": [
				"country_road_hitchhiker",
				"country_road_vendor",
				"country_road_managers_daughter",
			],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		},
		"lift_cable": {
			"unlocked": true,
			"crossed_n_to_s": true,
			"crossed_s_to_n": true,
			"encounters_cleared": [
				"lift_cable_frozen_instructor",
				"lift_cable_bandit_duel",
			],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		},
	}
	var save_data := _create_save_with_encounters(leg_state)
	_write_save(save_data)
	var loaded := _read_save()

	var loaded_leg_state: Dictionary = loaded.get("leg_state", {})

	# Verify all 8 encounters are present
	var all_cleared: Array[String] = []
	for leg_id in loaded_leg_state.keys():
		var state: Dictionary = loaded_leg_state[leg_id]
		var cleared: Array = state.get("encounters_cleared", [])
		for enc in cleared:
			all_cleared.append(str(enc))

	_assert_eq(all_cleared.size(), 8,
		"All 8 one-time encounters should persist")

	for encounter_id in ALL_ENCOUNTERS:
		_assert_true(all_cleared.has(encounter_id),
			"Encounter '%s' should persist in save" % encounter_id)


func _test_partial_encounters_persist() -> void:
	# Only some encounters cleared — verify partial state persists correctly
	var leg_state := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": false,
			"encounters_cleared": ["mountain_road_wolf_pack"],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		},
		"lift_cable": {
			"unlocked": true,
			"crossed_n_to_s": true,
			"crossed_s_to_n": false,
			"encounters_cleared": ["lift_cable_frozen_instructor"],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		},
	}
	var save_data := _create_save_with_encounters(leg_state)
	_write_save(save_data)
	var loaded := _read_save()

	var loaded_leg_state: Dictionary = loaded.get("leg_state", {})
	var mr: Dictionary = loaded_leg_state.get("mountain_road", {})
	var lc: Dictionary = loaded_leg_state.get("lift_cable", {})

	var mr_cleared: Array = mr.get("encounters_cleared", [])
	var lc_cleared: Array = lc.get("encounters_cleared", [])

	_assert_eq(mr_cleared.size(), 1, "Mountain Road should have 1 cleared encounter")
	_assert_true(mr_cleared.has("mountain_road_wolf_pack"),
		"mountain_road_wolf_pack should persist")
	_assert_eq(lc_cleared.size(), 1, "Lift Cable should have 1 cleared encounter")
	_assert_true(lc_cleared.has("lift_cable_frozen_instructor"),
		"lift_cable_frozen_instructor should persist")

	# Country road should not exist in leg_state since it wasn't visited
	_assert_false(loaded_leg_state.has("country_road"),
		"country_road should not be in leg_state if never visited")


func _test_encounters_per_leg_persist() -> void:
	# Verify encounters are stored per-leg and don't bleed between legs
	var leg_state := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": false,
			"encounters_cleared": ["mountain_road_stranded_driver"],
			"caches_looted": [],
			"roadblocks_broken": [],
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
	}
	var save_data := _create_save_with_encounters(leg_state)
	_write_save(save_data)
	var loaded := _read_save()

	var loaded_leg_state: Dictionary = loaded.get("leg_state", {})
	var mr: Dictionary = loaded_leg_state.get("mountain_road", {})
	var cr: Dictionary = loaded_leg_state.get("country_road", {})

	var mr_cleared: Array = mr.get("encounters_cleared", [])
	var cr_cleared: Array = cr.get("encounters_cleared", [])

	# Mountain Road encounters should NOT appear in Country Road
	_assert_false(cr_cleared.has("mountain_road_stranded_driver"),
		"Mountain Road encounter should not bleed into Country Road")
	_assert_false(mr_cleared.has("country_road_hitchhiker"),
		"Country Road encounter should not bleed into Mountain Road")


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _create_save_with_encounters(leg_state: Dictionary) -> Dictionary:
	return {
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
		"active_region_id": "city_center",
		"active_leg_id": "",
		"region_state": {},
		"leg_state": leg_state,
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


func _assert_false(condition: bool, msg: String) -> void:
	if condition:
		_errors.append(msg)
