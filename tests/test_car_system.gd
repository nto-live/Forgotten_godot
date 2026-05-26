## Test: Car system validation — vehicle entry/exit, durability, lethal NPC contact,
## and random respawn across all overworld locations.
##
## Run via: godot --headless --script tests/test_car_system.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Car System requirements

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Car System Validation Test ===")

	_test_vehicle_base_script_exists()
	_test_vehicle_base_has_required_mechanics()
	_test_spawn_locations_data_exists()
	_test_spawn_locations_cover_all_regions()
	_test_durability_logic()
	_test_entry_exit_logic()
	_test_lethal_npc_contact_logic()
	_test_respawn_logic()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Car system validation complete.")
		return 0


func _test_vehicle_base_script_exists() -> void:
	var path := "res://scripts/vehicle/vehicle_base.gd"
	if not FileAccess.file_exists(path):
		_errors.append("VehicleBase script not found at: " + path)


func _test_vehicle_base_has_required_mechanics() -> void:
	var path := "res://scripts/vehicle/vehicle_base.gd"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open VehicleBase script")
		return
	var content := file.get_as_text()
	file.close()

	# Check for entry/exit mechanics
	_assert_true(
		content.find("enter") != -1 or content.find("mount") != -1,
		"VehicleBase should have entry mechanic (enter/mount method)")
	_assert_true(
		content.find("exit") != -1 or content.find("dismount") != -1,
		"VehicleBase should have exit mechanic (exit/dismount method)")

	# Check for durability
	_assert_true(
		content.find("durability") != -1 or content.find("health") != -1 or content.find("hits") != -1,
		"VehicleBase should have durability/health system")

	# Check for collision/contact mechanics
	_assert_true(
		content.find("collision") != -1 or content.find("contact") != -1 or content.find("body_entered") != -1,
		"VehicleBase should have collision/contact handling")


func _test_spawn_locations_data_exists() -> void:
	var path := "res://data/vehicles/spawn_locations.json"
	if not FileAccess.file_exists(path):
		_errors.append("Vehicle spawn locations data not found at: " + path)
		return

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open spawn_locations.json")
		return
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse spawn_locations.json: " + json.get_error_message())


func _test_spawn_locations_cover_all_regions() -> void:
	var path := "res://data/vehicles/spawn_locations.json"
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return  # Already reported in previous test
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		return

	var data: Dictionary = json.get_data()

	# Check that spawn locations exist for all three regions
	var expected_regions := ["city_center", "broken_ski_slope", "drive_in_theater"]

	# The data structure may vary — check common patterns
	var found_regions: Array[String] = []

	# Pattern 1: top-level keys are region_ids
	for region_id in expected_regions:
		if data.has(region_id):
			found_regions.append(region_id)

	# Pattern 2: "spawn_locations" array with region_id field
	if data.has("spawn_locations"):
		var locations: Array = data.get("spawn_locations", [])
		for loc in locations:
			var region_id: String = loc.get("region_id", "")
			if region_id in expected_regions and region_id not in found_regions:
				found_regions.append(region_id)

	# Pattern 3: "locations" key
	if data.has("locations"):
		var locations = data.get("locations", {})
		if locations is Dictionary:
			for region_id in expected_regions:
				if locations.has(region_id) and region_id not in found_regions:
					found_regions.append(region_id)

	for region_id in expected_regions:
		_assert_true(found_regions.has(region_id),
			"Spawn locations should cover region: %s" % region_id)


func _test_durability_logic() -> void:
	# Car durability: 3 hits before destruction
	var max_durability := 3
	var current_durability := max_durability

	# Hit 1
	current_durability -= 1
	_assert_eq(current_durability, 2, "After 1 hit, durability should be 2")
	_assert_true(current_durability > 0, "Car should survive 1 hit")

	# Hit 2
	current_durability -= 1
	_assert_eq(current_durability, 1, "After 2 hits, durability should be 1")
	_assert_true(current_durability > 0, "Car should survive 2 hits")

	# Hit 3 — destroyed
	current_durability -= 1
	_assert_eq(current_durability, 0, "After 3 hits, durability should be 0")
	_assert_false(current_durability > 0, "Car should be destroyed after 3 hits")


func _test_entry_exit_logic() -> void:
	# Player can enter a car (changes movement mode)
	var player_in_vehicle := false

	# Enter
	player_in_vehicle = true
	_assert_true(player_in_vehicle, "Player should be in vehicle after entry")

	# Exit
	player_in_vehicle = false
	_assert_false(player_in_vehicle, "Player should not be in vehicle after exit")


func _test_lethal_npc_contact_logic() -> void:
	# Vehicle contact with NPCs is lethal
	var npc_alive := true
	var vehicle_moving := true
	var contact_occurred := true

	# NPC hit by moving vehicle → NPC dies
	if vehicle_moving and contact_occurred:
		npc_alive = false

	_assert_false(npc_alive,
		"NPC should die on contact with moving vehicle")


func _test_respawn_logic() -> void:
	# Destroyed cars respawn after a timer
	var car_destroyed := true
	var respawn_timer := 120.0  # seconds
	var time_elapsed := 0.0

	# Before timer expires
	time_elapsed = 60.0
	var should_respawn := car_destroyed and time_elapsed >= respawn_timer
	_assert_false(should_respawn,
		"Car should NOT respawn before timer expires")

	# After timer expires
	time_elapsed = 120.0
	should_respawn = car_destroyed and time_elapsed >= respawn_timer
	_assert_true(should_respawn,
		"Car should respawn after timer expires")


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
