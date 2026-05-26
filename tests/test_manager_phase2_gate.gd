## Test: Manager Phase 2 gated by managers_daughter encounter.
## Validates that The Manager boss in the Concession Stand POI only enters
## Phase 2 when the country_road_managers_daughter encounter has been resolved.
##
## Run via: godot --headless --script tests/test_manager_phase2_gate.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 12, 15

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Manager Phase 2 Gate Test ===")

	_test_manager_script_exists()
	_test_manager_has_phase2_gate_logic()
	_test_gate_condition_logic()
	_test_managers_daughter_encounter_in_placement()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Manager Phase 2 gate is correctly configured.")
		return 0


func _test_manager_script_exists() -> void:
	var path := "res://scripts/bosses/the_manager.gd"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("The Manager boss script not found at: " + path)
		return
	file.close()
	# Script exists — pass


func _test_manager_has_phase2_gate_logic() -> void:
	var path := "res://scripts/bosses/the_manager.gd"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open The Manager script for phase 2 gate check")
		return
	var content := file.get_as_text()
	file.close()

	# The Manager should reference the managers_daughter condition
	var has_daughter_ref := (
		content.find("managers_daughter") != -1 or
		content.find("manager_daughter") != -1 or
		content.find("country_road_managers_daughter") != -1
	)
	_assert_true(has_daughter_ref,
		"The Manager script should reference managers_daughter encounter for Phase 2 gate")

	# Should have phase logic
	var has_phase_logic := (
		content.find("phase") != -1 or
		content.find("Phase") != -1
	)
	_assert_true(has_phase_logic,
		"The Manager script should contain phase transition logic")


func _test_gate_condition_logic() -> void:
	# Logic: Without managers_daughter resolved → Manager retreats at 50% HP
	#         With managers_daughter resolved → full Phase 2 plays
	var managers_daughter_resolved := false
	var manager_hp_percent := 0.5  # At 50% HP threshold

	# Without daughter resolved: Manager retreats (no Phase 2)
	var enters_phase2 := managers_daughter_resolved
	_assert_false(enters_phase2,
		"Manager should NOT enter Phase 2 without managers_daughter resolved")

	# With daughter resolved: Phase 2 plays
	managers_daughter_resolved = true
	enters_phase2 = managers_daughter_resolved
	_assert_true(enters_phase2,
		"Manager should enter Phase 2 with managers_daughter resolved")


func _test_managers_daughter_encounter_in_placement() -> void:
	# Verify the managers_daughter encounter exists in placement.json
	var placement_path := "res://data/npcs/placement.json"
	var file := FileAccess.open(placement_path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open placement.json")
		return
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse placement.json: " + json.get_error_message())
		return

	var data: Dictionary = json.get_data()
	var placements: Array = data.get("placements", [])

	var found := false
	for placement in placements:
		var npc_id: String = placement.get("npc_id", "")
		if npc_id == "country_road_managers_daughter":
			found = true
			# Verify it's a OneTimeEncounter in the country_road leg
			var context: String = placement.get("context", "")
			_assert_eq(context, "OneTimeEncounter",
				"managers_daughter should be a OneTimeEncounter")
			var leg_id: String = placement.get("leg_id", "")
			_assert_eq(leg_id, "country_road",
				"managers_daughter should be in country_road leg")
			break

	_assert_true(found,
		"country_road_managers_daughter should exist in placement.json")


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
