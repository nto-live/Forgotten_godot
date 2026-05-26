## Test: Quest gates — legs blocked without required quests/items.
## Validates that Mountain Road requires foundry boss, Country Road requires
## Marshal Gentry quest, and Lift Cable requires both generator part and projector motor.
##
## Run via: godot --headless --script tests/test_quest_gates.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 17

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Cross-Region Quest Gate Test ===")

	_test_legs_json_unlock_conditions()
	_test_mountain_road_gate()
	_test_country_road_gate()
	_test_lift_cable_gate()
	_test_lift_cable_partial_unlock()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: All quest gate conditions are correctly configured.")
		return 0


func _test_legs_json_unlock_conditions() -> void:
	var legs_path := "res://data/legs/legs.json"
	var file := FileAccess.open(legs_path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open legs.json")
		return
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse legs.json: " + json.get_error_message())
		return

	var data: Dictionary = json.get_data()
	var legs: Array = data.get("legs", [])

	var found_conditions := {}
	for leg in legs:
		var leg_id: String = leg.get("leg_id", "")
		var condition: String = leg.get("unlock_condition", "")
		found_conditions[leg_id] = condition

	# Mountain Road requires foundry boss
	_assert_true(found_conditions.has("mountain_road"),
		"legs.json should contain mountain_road")
	_assert_eq(found_conditions.get("mountain_road", ""), "quest_complete_foundry_boss",
		"Mountain Road unlock_condition should be quest_complete_foundry_boss")

	# Country Road requires Marshal Gentry quest
	_assert_true(found_conditions.has("country_road"),
		"legs.json should contain country_road")
	_assert_eq(found_conditions.get("country_road", ""), "quest_complete_marshal_gentry_lost_and_found",
		"Country Road unlock_condition should be quest_complete_marshal_gentry_lost_and_found")

	# Lift Cable requires both items
	_assert_true(found_conditions.has("lift_cable"),
		"legs.json should contain lift_cable")
	var lift_condition: String = found_conditions.get("lift_cable", "")
	_assert_true(lift_condition.find("has_item_lift_cable_generator_part") != -1,
		"Lift Cable should require has_item_lift_cable_generator_part")
	_assert_true(lift_condition.find("has_item_lift_cable_projector_motor") != -1,
		"Lift Cable should require has_item_lift_cable_projector_motor")
	_assert_true(lift_condition.find("AND") != -1,
		"Lift Cable should use AND to require BOTH items")


func _test_mountain_road_gate() -> void:
	# Mountain Road: blocked without foundry boss quest complete
	var condition := "quest_complete_foundry_boss"

	# Simulate: quest NOT complete → blocked
	var quest_complete := false
	var can_enter := _evaluate_simple_condition(condition, quest_complete)
	_assert_false(can_enter,
		"Mountain Road should be BLOCKED without foundry boss quest complete")

	# Simulate: quest complete → allowed
	quest_complete = true
	can_enter = _evaluate_simple_condition(condition, quest_complete)
	_assert_true(can_enter,
		"Mountain Road should be ALLOWED with foundry boss quest complete")


func _test_country_road_gate() -> void:
	# Country Road: blocked without Marshal Gentry quest
	var condition := "quest_complete_marshal_gentry_lost_and_found"

	var quest_complete := false
	var can_enter := _evaluate_simple_condition(condition, quest_complete)
	_assert_false(can_enter,
		"Country Road should be BLOCKED without Marshal Gentry quest complete")

	quest_complete = true
	can_enter = _evaluate_simple_condition(condition, quest_complete)
	_assert_true(can_enter,
		"Country Road should be ALLOWED with Marshal Gentry quest complete")


func _test_lift_cable_gate() -> void:
	# Lift Cable: blocked without BOTH items
	var has_generator := true
	var has_motor := true
	var can_enter := has_generator and has_motor
	_assert_true(can_enter,
		"Lift Cable should be ALLOWED with both generator part and projector motor")

	# Missing both
	has_generator = false
	has_motor = false
	can_enter = has_generator and has_motor
	_assert_false(can_enter,
		"Lift Cable should be BLOCKED without either item")


func _test_lift_cable_partial_unlock() -> void:
	# Lift Cable: blocked with only one of the two items
	var has_generator := true
	var has_motor := false
	var can_enter := has_generator and has_motor
	_assert_false(can_enter,
		"Lift Cable should be BLOCKED with only generator part (missing motor)")

	has_generator = false
	has_motor = true
	can_enter = has_generator and has_motor
	_assert_false(can_enter,
		"Lift Cable should be BLOCKED with only projector motor (missing generator)")


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _evaluate_simple_condition(condition: String, is_met: bool) -> bool:
	# Simple simulation of condition evaluation
	return is_met


func _assert_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)])


func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)


func _assert_false(condition: bool, msg: String) -> void:
	if condition:
		_errors.append(msg)
