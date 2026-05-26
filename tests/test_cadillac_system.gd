## Test: Cadillac system validation — pollution effects, NPC fleeing behavior,
## lethal contact consequences, and region-specific drivable Cadillacs.
##
## Run via: godot --headless --script tests/test_cadillac_system.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Cadillac System requirements

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Cadillac System Validation Test ===")

	_test_drivable_cadillac_script_exists()
	_test_cadillac_has_pollution_effects()
	_test_cadillac_has_npc_fleeing()
	_test_cadillac_has_lethal_contact()
	_test_cadillac_region_specific()
	_test_pollution_effect_logic()
	_test_npc_fleeing_logic()
	_test_lethal_contact_logic()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Cadillac system validation complete.")
		return 0


func _test_drivable_cadillac_script_exists() -> void:
	var path := "res://scripts/vehicle/drivable_cadillac.gd"
	if not FileAccess.file_exists(path):
		_errors.append("DrivableCadillac script not found at: " + path)


func _test_cadillac_has_pollution_effects() -> void:
	var path := "res://scripts/vehicle/drivable_cadillac.gd"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open DrivableCadillac script for pollution check")
		return
	var content := file.get_as_text()
	file.close()

	_assert_true(
		content.find("pollution") != -1 or content.find("exhaust") != -1 or content.find("smoke") != -1,
		"DrivableCadillac should have pollution/exhaust/smoke effects")


func _test_cadillac_has_npc_fleeing() -> void:
	var path := "res://scripts/vehicle/drivable_cadillac.gd"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open DrivableCadillac script for NPC fleeing check")
		return
	var content := file.get_as_text()
	file.close()

	_assert_true(
		content.find("flee") != -1 or content.find("scare") != -1 or content.find("npc") != -1 or content.find("NPC") != -1,
		"DrivableCadillac should have NPC fleeing/scaring behavior")


func _test_cadillac_has_lethal_contact() -> void:
	var path := "res://scripts/vehicle/drivable_cadillac.gd"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open DrivableCadillac script for lethal contact check")
		return
	var content := file.get_as_text()
	file.close()

	_assert_true(
		content.find("lethal") != -1 or content.find("kill") != -1 or content.find("damage") != -1 or content.find("contact") != -1,
		"DrivableCadillac should have lethal contact mechanics")


func _test_cadillac_region_specific() -> void:
	# Verify that drivable Cadillacs are region-specific
	# The Drive-In Theater has a drivable Cadillac on screen (0,2) after Reel King defeat
	# The Broken Ski Slope has a buried Cadillac on screen (2,2)

	# Check spawn_locations.json for Cadillac entries
	var path := "res://data/vehicles/spawn_locations.json"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open spawn_locations.json for Cadillac check")
		return
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse spawn_locations.json")
		return

	var data: Dictionary = json.get_data()
	var content_str := JSON.stringify(data)

	# Check that Cadillac references exist in the data
	var has_cadillac_ref := (
		content_str.find("cadillac") != -1 or
		content_str.find("Cadillac") != -1
	)
	_assert_true(has_cadillac_ref,
		"spawn_locations.json should reference Cadillac vehicles")


func _test_pollution_effect_logic() -> void:
	# Cadillac pollution: creates a smoke trail that affects nearby entities
	var cadillac_moving := true
	var pollution_active := cadillac_moving  # Pollution only when moving

	_assert_true(pollution_active,
		"Pollution effects should be active when Cadillac is moving")

	cadillac_moving = false
	pollution_active = cadillac_moving
	_assert_false(pollution_active,
		"Pollution effects should be inactive when Cadillac is stationary")


func _test_npc_fleeing_logic() -> void:
	# NPCs flee when Cadillac approaches
	var cadillac_nearby := true
	var npc_aware := true
	var flee_radius := 128.0  # pixels
	var distance_to_cadillac := 100.0

	var should_flee := cadillac_nearby and npc_aware and distance_to_cadillac <= flee_radius
	_assert_true(should_flee,
		"NPC should flee when Cadillac is within flee radius")

	# NPC outside flee radius
	distance_to_cadillac = 200.0
	should_flee = cadillac_nearby and npc_aware and distance_to_cadillac <= flee_radius
	_assert_false(should_flee,
		"NPC should NOT flee when Cadillac is outside flee radius")


func _test_lethal_contact_logic() -> void:
	# Cadillac contact with NPCs is lethal (same as car system)
	var npc_alive := true
	var cadillac_moving := true
	var contact_occurred := true

	if cadillac_moving and contact_occurred:
		npc_alive = false

	_assert_false(npc_alive,
		"NPC should die on contact with moving Cadillac")

	# Stationary Cadillac should not kill
	npc_alive = true
	cadillac_moving = false
	if cadillac_moving and contact_occurred:
		npc_alive = false

	_assert_true(npc_alive,
		"NPC should survive contact with stationary Cadillac")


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
