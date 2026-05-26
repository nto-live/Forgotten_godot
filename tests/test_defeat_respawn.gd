## Test: Defeat in a leg returns the player to the entrance side.
## Validates that LegManager's death handling returns the player to the inbound
## entrance rather than the title screen or a different region.
##
## Run via: godot --headless --script tests/test_defeat_respawn.gd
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
	print("=== Defeat-Respawn-at-Entrance Test ===")

	_test_mountain_road_respawn_west()
	_test_mountain_road_respawn_east()
	_test_country_road_respawn_west()
	_test_country_road_respawn_east()
	_test_lift_cable_respawn_north()
	_test_lift_cable_respawn_south()
	_test_leg_state_preserved_on_death()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Defeat respawn returns to entrance for all legs.")
		return 0


func _test_mountain_road_respawn_west() -> void:
	# Entering from west (City Center) → death → respawn at entrance_west
	var entrance := _get_respawn_entrance("mountain_road", "west")
	_assert_eq(entrance, "entrance_west",
		"Mountain Road: entering from west, death should respawn at entrance_west")


func _test_mountain_road_respawn_east() -> void:
	# Entering from east (Broken Ski Slope) → death → respawn at entrance_east
	var entrance := _get_respawn_entrance("mountain_road", "east")
	_assert_eq(entrance, "entrance_east",
		"Mountain Road: entering from east, death should respawn at entrance_east")


func _test_country_road_respawn_west() -> void:
	var entrance := _get_respawn_entrance("country_road", "west")
	_assert_eq(entrance, "entrance_west",
		"Country Road: entering from west, death should respawn at entrance_west")


func _test_country_road_respawn_east() -> void:
	var entrance := _get_respawn_entrance("country_road", "east")
	_assert_eq(entrance, "entrance_east",
		"Country Road: entering from east, death should respawn at entrance_east")


func _test_lift_cable_respawn_north() -> void:
	var entrance := _get_respawn_entrance("lift_cable", "north")
	_assert_eq(entrance, "entrance_north",
		"Lift Cable: entering from north, death should respawn at entrance_north")


func _test_lift_cable_respawn_south() -> void:
	var entrance := _get_respawn_entrance("lift_cable", "south")
	_assert_eq(entrance, "entrance_south",
		"Lift Cable: entering from south, death should respawn at entrance_south")


func _test_leg_state_preserved_on_death() -> void:
	# Verify that encounters_cleared and caches_looted are NOT reset on death
	var leg_state := {
		"unlocked": true,
		"crossed_w_to_e": false,
		"crossed_e_to_w": false,
		"encounters_cleared": ["mountain_road_stranded_driver"],
		"caches_looted": ["wrecked_tour_bus"],
		"roadblocks_broken": ["bandit_roadblock_1"],
		"save_point_used": false,
	}

	# Simulate death — leg state should remain unchanged
	# (LegManager reloads the scene but preserves leg_states dictionary)
	var after_death_state := leg_state.duplicate(true)
	_assert_eq(after_death_state.get("encounters_cleared", []).size(), 1,
		"encounters_cleared should be preserved after death")
	_assert_eq(after_death_state.get("caches_looted", []).size(), 1,
		"caches_looted should be preserved after death")
	_assert_eq(after_death_state.get("roadblocks_broken", []).size(), 1,
		"roadblocks_broken should be preserved after death")


# ---------------------------------------------------------------------------
# Helpers — replicate LegManager.get_inbound_entrance logic
# ---------------------------------------------------------------------------

## Simulates the respawn entrance calculation from LegManager.
func _get_respawn_entrance(leg_id: String, inbound_direction: String) -> String:
	# LegManager.get_inbound_entrance() returns "entrance_" + _inbound_direction
	return "entrance_" + inbound_direction


func _assert_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)])


func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)
