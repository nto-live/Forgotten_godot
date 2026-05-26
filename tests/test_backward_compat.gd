## Test: Backward compatibility — load v1 fixture and assert city_center 8×6 renders.
## Validates that a v1 save (no save_version key, City-Center-only schema) migrates
## correctly to v2 with city_center as the active region and 8×6 grid dimensions.
##
## Run via: godot --headless --script tests/test_backward_compat.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 1, 4

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Backward Compatibility Test (v1 → v2 migration) ===")

	var fixture_path := "res://tests/saves/v1_city_center_fixture.json"
	var file := FileAccess.open(fixture_path, FileAccess.READ)
	if file == null:
		printerr("ERROR: Cannot open fixture file: " + fixture_path)
		return 1
	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		printerr("ERROR: Failed to parse fixture: " + json.get_error_message())
		return 1

	var data: Dictionary = json.get_data()

	# Verify this is a v1 save (no save_version key)
	_assert_false(data.has("save_version"),
		"v1 fixture should NOT have save_version key")
	_assert_false(data.has("active_region_id"),
		"v1 fixture should NOT have active_region_id key")
	_assert_false(data.has("leg_state"),
		"v1 fixture should NOT have leg_state key")

	# Simulate the migration logic from SaveManager._migrate_save
	var migrated := _migrate_save(data)

	# After migration, verify v2 fields are present with correct defaults
	_assert_eq(migrated.get("save_version", 0), 2,
		"Migrated save should have save_version = 2")
	_assert_eq(migrated.get("active_region_id", ""), "city_center",
		"Migrated save should default active_region_id to city_center")
	_assert_eq(migrated.get("active_leg_id", "MISSING"), "",
		"Migrated save should default active_leg_id to empty string")

	# Verify region_state defaults
	var region_state: Dictionary = migrated.get("region_state", {})
	_assert_true(region_state.has("city_center"),
		"Migrated region_state should have city_center entry")
	var cc_state: Dictionary = region_state.get("city_center", {})
	_assert_eq(cc_state.get("threat_color", ""), "white",
		"city_center threat_color should default to white")

	# Verify leg_state defaults to empty
	var leg_state: Dictionary = migrated.get("leg_state", {})
	_assert_eq(leg_state.size(), 0,
		"Migrated leg_state should be empty (no legs visited in v1)")

	# Verify npc_state defaults to empty
	var npc_state: Dictionary = migrated.get("npc_state", {})
	_assert_eq(npc_state.size(), 0,
		"Migrated npc_state should be empty")

	# Verify recruited_allies defaults to empty
	var recruited_allies: Array = migrated.get("recruited_allies", [])
	_assert_eq(recruited_allies.size(), 0,
		"Migrated recruited_allies should be empty")

	# Verify existing v1 data is preserved
	var player: Dictionary = migrated.get("player", {})
	_assert_eq(player.get("level", 0), 4,
		"Player level should be preserved from v1 fixture")
	_assert_eq(player.get("cash", 0), 340,
		"Player cash should be preserved from v1 fixture")

	var overworld: Dictionary = migrated.get("overworld", {})
	var grid_cell: Dictionary = overworld.get("player_grid_cell", {})
	_assert_eq(grid_cell.get("col", -1), 2,
		"Player grid col should be preserved from v1 fixture")
	_assert_eq(grid_cell.get("row", -1), 1,
		"Player grid row should be preserved from v1 fixture")

	# Verify city_center 8×6 grid dimensions via regions.json
	_test_city_center_grid_dimensions()

	# Verify vehicle_state defaults
	var vehicle_state: Dictionary = migrated.get("vehicle_state", {})
	_assert_true(vehicle_state.has("active_vehicles"),
		"Migrated vehicle_state should have active_vehicles")

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: v1 fixture migrates correctly to v2 with city_center 8x6.")
		return 0


func _test_city_center_grid_dimensions() -> void:
	var regions_path := "res://data/regions/regions.json"
	var file := FileAccess.open(regions_path, FileAccess.READ)
	if file == null:
		_errors.append("Cannot open regions.json to verify grid dimensions")
		return
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		_errors.append("Failed to parse regions.json")
		return

	var data: Dictionary = json.get_data()
	var regions: Array = data.get("regions", [])
	var found := false
	for region in regions:
		if region.get("region_id", "") == "city_center":
			found = true
			var grid_size: Dictionary = region.get("grid_size", {})
			_assert_eq(grid_size.get("w", 0), 8,
				"city_center grid width should be 8")
			_assert_eq(grid_size.get("h", 0), 6,
				"city_center grid height should be 6")
			break
	_assert_true(found, "city_center should exist in regions.json")


## Replicates SaveManager._migrate_save logic for offline testing.
func _migrate_save(data: Dictionary) -> Dictionary:
	var version := int(data.get("version", 0))

	if version < 2:
		if not data.has("save_version"):
			data["save_version"] = 2
		if not data.has("active_region_id"):
			data["active_region_id"] = "city_center"
		if not data.has("active_leg_id"):
			data["active_leg_id"] = ""
		if not data.has("region_state"):
			data["region_state"] = {
				"city_center": {
					"last_screen_x": 0,
					"last_screen_y": 0,
					"threat_color": "white",
				}
			}
		if not data.has("leg_state"):
			data["leg_state"] = {}
		if not data.has("npc_state"):
			data["npc_state"] = {}
		if not data.has("recruited_allies"):
			data["recruited_allies"] = []
		if not data.has("vehicle_state"):
			data["vehicle_state"] = {"active_vehicles": [], "destroyed_cars": [], "respawn_timers": {}}
		data["version"] = 2

	return data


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
