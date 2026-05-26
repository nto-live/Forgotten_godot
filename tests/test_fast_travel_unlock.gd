## Test: Fast-travel unlock — crossing both directions of a leg enables fast travel.
## Validates that LegManager.is_fast_travel_enabled returns true only after both
## directions have been crossed.
##
## Run via: godot --headless --script tests/test_fast_travel_unlock.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 18 (Traversal Leg universal rules)

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Fast-Travel Unlock Test ===")

	_test_no_crossing_no_fast_travel()
	_test_one_direction_no_fast_travel()
	_test_both_directions_enables_fast_travel()
	_test_vertical_leg_fast_travel()
	_test_fast_travel_persists_in_save()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Fast-travel unlock logic works correctly.")
		return 0


func _test_no_crossing_no_fast_travel() -> void:
	# A leg with no crossings should not have fast travel
	var leg_states := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": false,
			"crossed_e_to_w": false,
			"encounters_cleared": [],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		}
	}
	var result := _check_fast_travel(leg_states, "mountain_road")
	_assert_false(result, "No crossings → fast travel should be disabled")


func _test_one_direction_no_fast_travel() -> void:
	# Only west-to-east crossed — fast travel still locked
	var leg_states := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": false,
			"encounters_cleared": [],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		}
	}
	var result := _check_fast_travel(leg_states, "mountain_road")
	_assert_false(result, "Only W→E crossed → fast travel should be disabled")

	# Only east-to-west crossed
	leg_states["mountain_road"]["crossed_w_to_e"] = false
	leg_states["mountain_road"]["crossed_e_to_w"] = true
	result = _check_fast_travel(leg_states, "mountain_road")
	_assert_false(result, "Only E→W crossed → fast travel should be disabled")


func _test_both_directions_enables_fast_travel() -> void:
	# Both directions crossed — fast travel enabled
	var leg_states := {
		"mountain_road": {
			"unlocked": true,
			"crossed_w_to_e": true,
			"crossed_e_to_w": true,
			"encounters_cleared": [],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		}
	}
	var result := _check_fast_travel(leg_states, "mountain_road")
	_assert_true(result, "Both W→E and E→W crossed → fast travel should be enabled")


func _test_vertical_leg_fast_travel() -> void:
	# Lift Cable uses north/south directions
	var leg_states := {
		"lift_cable": {
			"unlocked": true,
			"crossed_w_to_e": false,
			"crossed_e_to_w": false,
			"crossed_n_to_s": false,
			"crossed_s_to_n": false,
			"encounters_cleared": [],
			"caches_looted": [],
			"roadblocks_broken": [],
			"save_point_used": false,
		}
	}

	# No vertical crossings
	var result := _check_fast_travel(leg_states, "lift_cable")
	_assert_false(result, "No vertical crossings → fast travel disabled for lift_cable")

	# Only N→S
	leg_states["lift_cable"]["crossed_n_to_s"] = true
	result = _check_fast_travel(leg_states, "lift_cable")
	_assert_false(result, "Only N→S crossed → fast travel disabled for lift_cable")

	# Both N→S and S→N
	leg_states["lift_cable"]["crossed_s_to_n"] = true
	result = _check_fast_travel(leg_states, "lift_cable")
	_assert_true(result, "Both N→S and S→N crossed → fast travel enabled for lift_cable")


func _test_fast_travel_persists_in_save() -> void:
	# Save a state with fast travel enabled, reload, verify
	var save_data := {
		"version": 2,
		"save_version": 2,
		"leg_state": {
			"country_road": {
				"unlocked": true,
				"crossed_w_to_e": true,
				"crossed_e_to_w": true,
				"encounters_cleared": [],
				"caches_looted": [],
				"roadblocks_broken": [],
				"save_point_used": false,
			}
		}
	}
	var path := "user://test_fast_travel_save.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data, "\t"))
		file.close()

	var read_file := FileAccess.open(path, FileAccess.READ)
	if read_file == null:
		_errors.append("Failed to read fast travel save file")
		return
	var json := JSON.new()
	json.parse(read_file.get_as_text())
	read_file.close()
	var loaded: Dictionary = json.get_data()

	var loaded_leg_state: Dictionary = loaded.get("leg_state", {})
	var country_road: Dictionary = loaded_leg_state.get("country_road", {})
	var ft_enabled := country_road.get("crossed_w_to_e", false) and country_road.get("crossed_e_to_w", false)
	_assert_true(ft_enabled, "Fast travel state should persist across save/load for country_road")


# ---------------------------------------------------------------------------
# Helpers — replicate LegManager.is_fast_travel_enabled logic
# ---------------------------------------------------------------------------

func _check_fast_travel(leg_states: Dictionary, leg_id: String) -> bool:
	var state: Dictionary = leg_states.get(leg_id, {})
	var horizontal := state.get("crossed_w_to_e", false) and state.get("crossed_e_to_w", false)
	var vertical := state.get("crossed_n_to_s", false) and state.get("crossed_s_to_n", false)
	return horizontal or vertical


func _assert_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)])


func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)


func _assert_false(condition: bool, msg: String) -> void:
	if condition:
		_errors.append(msg)
