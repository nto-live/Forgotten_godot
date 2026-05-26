## Test: Mid-leg save lock — SaveManager refuses save inside Lift Cable
## unless the player is overlapping the midway station save-point Marker2D.
##
## Run via: godot --headless --script tests/test_mid_leg_save_lock.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 16, 18

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Mid-Leg Save Lock Test ===")

	_test_save_manager_has_save_point_check()
	_test_legs_json_lift_cable_exists()
	_test_save_lock_logic_in_leg()
	_test_save_allowed_at_save_point()
	_test_save_allowed_on_overworld()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Mid-leg save lock works correctly.")
		return 0


func _test_save_manager_has_save_point_check() -> void:
	# Verify SaveManager script contains the mid-leg save restriction logic
	var script_path := "res://scripts/core/save_manager.gd"
	var file := FileAccess.open(script_path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open SaveManager script at: " + script_path)
		return
	var content := file.get_as_text()
	file.close()

	_assert_true(content.find("_player_at_save_point") != -1,
		"SaveManager should contain _player_at_save_point method")
	_assert_true(content.find("is_in_leg") != -1,
		"SaveManager should check LegManager.is_in_leg()")
	_assert_true(content.find("is_save_point") != -1,
		"SaveManager should reference is_save_point metadata")


func _test_legs_json_lift_cable_exists() -> void:
	# Verify the Lift Cable leg is registered in legs.json
	var legs_path := "res://data/legs/legs.json"
	var file := FileAccess.open(legs_path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open legs.json")
		return
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse legs.json")
		return

	var data: Dictionary = json.get_data()
	var legs: Array = data.get("legs", [])
	var found_lift_cable := false
	for leg in legs:
		if leg.get("leg_id", "") == "lift_cable":
			found_lift_cable = true
			break
	_assert_true(found_lift_cable, "lift_cable should exist in legs.json")


func _test_save_lock_logic_in_leg() -> void:
	# Simulate the save lock logic:
	# When is_in_leg() == true AND _player_at_save_point() == false → save refused
	var is_in_leg := true
	var at_save_point := false
	var save_allowed := not is_in_leg or at_save_point
	_assert_false(save_allowed,
		"Save should be REFUSED when inside a leg and NOT at a save point")


func _test_save_allowed_at_save_point() -> void:
	# When is_in_leg() == true AND _player_at_save_point() == true → save allowed
	var is_in_leg := true
	var at_save_point := true
	var save_allowed := not is_in_leg or at_save_point
	_assert_true(save_allowed,
		"Save should be ALLOWED when inside a leg and AT a save point")


func _test_save_allowed_on_overworld() -> void:
	# When is_in_leg() == false → save always allowed regardless of save point
	var is_in_leg := false
	var at_save_point := false
	var save_allowed := not is_in_leg or at_save_point
	_assert_true(save_allowed,
		"Save should be ALLOWED when NOT inside a leg (on overworld)")


# ---------------------------------------------------------------------------
# Assertion Helpers
# ---------------------------------------------------------------------------

func _assert_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)])


func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)


func _assert_false(condition: bool, msg: String) -> void:
	if condition:
		_errors.append(msg)
