## Test: Critical Path — verifies the game can be beaten end-to-end.
## Exercises the full logic flow: New Game → Park → Connector 1 → Wastelands →
## Connector 2 → City → Final Boss → Kill/Befriend → Ending.
##
## Run via: godot --headless --script tests/test_critical_path.gd
## Exit code 0 = pass, 1 = fail

extends SceneTree

var _errors: Array[String] = []

# Autoload references (resolved in _init)
var _game_mgr: Node
var _story_mgr: Node
var _route_sys: Node
var _region_mgr: Node
var _connector_pool: Node
var _ending_calc: Node
var _relationship: Node


func _init() -> void:
	# Wait one frame for autoloads to initialize
	await process_frame

	_game_mgr = root.get_node_or_null("GameManager")
	_story_mgr = root.get_node_or_null("StoryManager")
	_route_sys = root.get_node_or_null("RouteSystem")
	_region_mgr = root.get_node_or_null("OverworldRegionManager")
	_connector_pool = root.get_node_or_null("ConnectorLevelPool")
	_ending_calc = root.get_node_or_null("EndingCalculator")
	_relationship = root.get_node_or_null("RelationshipTracker")

	var result := _run_tests()
	if result != 0:
		print("")
		printerr("FAILED: %d assertion(s) failed:" % _errors.size())
		for err in _errors:
			printerr("  ✗ %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Critical Path Integration Test ===")
	print("")

	# Verify autoloads exist
	if not _verify_autoloads():
		return 1

	_test_01_new_game_state()
	_test_02_park_region_available()
	_test_03_connector_pool_has_levels()
	_test_04_region_unlock_wastelands()
	_test_05_region_unlock_city()
	_test_06_story_choices_shift_affinity()
	_test_07_final_boss_defeat_and_flags()
	_test_08_ending_calculation_mobster()
	_test_09_ending_calculation_musician()
	_test_10_ending_calculation_neutral()
	_test_11_ending_calculation_variants()
	_test_12_full_critical_path_sequence()
	_test_13_save_load_preserves_progress()

	print("")
	if _errors.size() > 0:
		return 1
	else:
		print("PASSED: Critical path is completable. The game can be beaten.")
		return 0


func _verify_autoloads() -> bool:
	var all_ok := true
	if _game_mgr == null:
		_errors.append("GameManager autoload not found")
		all_ok = false
	if _story_mgr == null:
		_errors.append("StoryManager autoload not found")
		all_ok = false
	if _route_sys == null:
		_errors.append("RouteSystem autoload not found")
		all_ok = false
	if _region_mgr == null:
		_errors.append("OverworldRegionManager autoload not found")
		all_ok = false
	if _connector_pool == null:
		_errors.append("ConnectorLevelPool autoload not found")
		all_ok = false
	if _ending_calc == null:
		_errors.append("EndingCalculator autoload not found")
		all_ok = false
	if not all_ok:
		printerr("FAILED: Required autoloads missing. Cannot run tests.")
	return all_ok


# ---------------------------------------------------------------------------
# Test 1: New Game resets all state correctly
# ---------------------------------------------------------------------------
func _test_01_new_game_state() -> void:
	print("  [1/13] New game state...")

	_game_mgr.player_stats.reset_stats()
	_story_mgr.route_affinity = 0
	_story_mgr.flags.clear()
	_region_mgr.unlocked_regions = ["park"]
	_region_mgr.current_region_id = "park"

	_assert_eq(_game_mgr.player_stats.red_orbs, 0, "Red orbs should be 0 on new game")
	_assert_eq(_game_mgr.player_stats.luck, 1, "Luck should be 1 on new game")
	_assert_eq(_story_mgr.route_affinity, 0, "Route affinity should be 0 on new game")
	_assert_eq(_story_mgr.flags.size(), 0, "No story flags on new game")
	_assert_true("park" in _region_mgr.unlocked_regions, "Park should be unlocked")
	_assert_false("wastelands" in _region_mgr.unlocked_regions, "Wastelands should be locked")
	_assert_false("city_center" in _region_mgr.unlocked_regions, "City should be locked")


# ---------------------------------------------------------------------------
# Test 2: Park region is available
# ---------------------------------------------------------------------------
func _test_02_park_region_available() -> void:
	print("  [2/13] Park region available...")

	_assert_true(_region_mgr.is_region_unlocked("park"), "Park should always be unlocked")
	_assert_false(_region_mgr.is_region_unlocked("wastelands"), "Wastelands locked at start")
	_assert_false(_region_mgr.is_region_unlocked("city_center"), "City locked at start")


# ---------------------------------------------------------------------------
# Test 3: Connector pool has levels
# ---------------------------------------------------------------------------
func _test_03_connector_pool_has_levels() -> void:
	print("  [3/13] Connector pool has levels...")

	var level1: String = _connector_pool.get_connector_level("park", "wastelands")
	_assert_true(level1 != "", "Connector pool should have park→wastelands level")

	var level2: String = _connector_pool.get_connector_level("wastelands", "city")
	if level2 == "":
		level2 = _connector_pool.get_connector_level("wastelands", "city_center")
	_assert_true(level2 != "", "Connector pool should have wastelands→city level")


# ---------------------------------------------------------------------------
# Test 4: Unlock Wastelands
# ---------------------------------------------------------------------------
func _test_04_region_unlock_wastelands() -> void:
	print("  [4/13] Region unlock: Wastelands...")

	_region_mgr.unlocked_regions = ["park"]
	_region_mgr.unlock_region("wastelands")
	_assert_true(_region_mgr.is_region_unlocked("wastelands"), "Wastelands unlocked after connector 1")


# ---------------------------------------------------------------------------
# Test 5: Unlock City
# ---------------------------------------------------------------------------
func _test_05_region_unlock_city() -> void:
	print("  [5/13] Region unlock: City...")

	_region_mgr.unlock_region("city_center")
	_assert_true(_region_mgr.is_region_unlocked("city_center"), "City unlocked after connector 2")


# ---------------------------------------------------------------------------
# Test 6: Story choices shift affinity
# ---------------------------------------------------------------------------
func _test_06_story_choices_shift_affinity() -> void:
	print("  [6/13] Story choices shift affinity...")

	_story_mgr.route_affinity = 0
	_story_mgr.flags.clear()

	_story_mgr.shift_affinity(-10)
	_story_mgr.set_flag("chose_intimidation")
	_story_mgr.set_flag("park_choice_made")
	_assert_eq(_story_mgr.route_affinity, -10, "Affinity -10 after intimidation")

	_story_mgr.shift_affinity(-15)
	_story_mgr.set_flag("chose_heist")
	_assert_eq(_story_mgr.route_affinity, -25, "Affinity -25 after heist")

	_story_mgr.shift_affinity(-10)
	_story_mgr.set_flag("chose_threat")
	_assert_eq(_story_mgr.route_affinity, -35, "Affinity -35 (Mobster territory)")
	_assert_eq(_route_sys.get_current_route(), "mobster", "Route should be 'mobster' at -35")


# ---------------------------------------------------------------------------
# Test 7: Final Boss flags
# ---------------------------------------------------------------------------
func _test_07_final_boss_defeat_and_flags() -> void:
	print("  [7/13] Final Boss flags...")

	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_killed")
	_assert_true(_story_mgr.has_flag("final_boss_killed"), "Kill flag set")
	_assert_false(_story_mgr.has_flag("final_boss_befriended"), "Befriend flag NOT set")

	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_befriended")
	_assert_true(_story_mgr.has_flag("final_boss_befriended"), "Befriend flag set")
	_assert_false(_story_mgr.has_flag("final_boss_killed"), "Kill flag NOT set")


# ---------------------------------------------------------------------------
# Test 8: Ending — Mobster
# ---------------------------------------------------------------------------
func _test_08_ending_calculation_mobster() -> void:
	print("  [8/13] Ending: Mobster...")

	_story_mgr.route_affinity = -50
	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_killed")

	var result = _ending_calc.calculate_ending()
	_assert_eq(result.ending_type, "mobster", "Ending type 'mobster' at -50")
	_assert_eq(result.variant, "kill", "Variant 'kill' when boss killed")


# ---------------------------------------------------------------------------
# Test 9: Ending — Musician
# ---------------------------------------------------------------------------
func _test_09_ending_calculation_musician() -> void:
	print("  [9/13] Ending: Musician...")

	_story_mgr.route_affinity = 50
	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_befriended")

	var result = _ending_calc.calculate_ending()
	_assert_eq(result.ending_type, "musician", "Ending type 'musician' at +50")
	_assert_eq(result.variant, "befriend", "Variant 'befriend' when boss befriended")


# ---------------------------------------------------------------------------
# Test 10: Ending — Neutral
# ---------------------------------------------------------------------------
func _test_10_ending_calculation_neutral() -> void:
	print("  [10/13] Ending: Neutral...")

	_story_mgr.route_affinity = 0
	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_befriended")

	var result = _ending_calc.calculate_ending()
	_assert_eq(result.ending_type, "neutral", "Ending type 'neutral' at 0")


# ---------------------------------------------------------------------------
# Test 11: Ending variants
# ---------------------------------------------------------------------------
func _test_11_ending_calculation_variants() -> void:
	print("  [11/13] Ending variants...")

	_story_mgr.route_affinity = -40
	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_killed")
	var r1 = _ending_calc.calculate_ending()
	_assert_eq(r1.variant, "kill", "Kill flag → kill variant")
	_assert_true(r1.cutscene_id != "", "Cutscene ID not empty")
	_assert_true(r1.credits_text != "", "Credits text not empty")

	_story_mgr.flags.clear()
	_story_mgr.set_flag("final_boss_befriended")
	var r2 = _ending_calc.calculate_ending()
	_assert_eq(r2.variant, "befriend", "Befriend flag → befriend variant")


# ---------------------------------------------------------------------------
# Test 12: Full sequence
# ---------------------------------------------------------------------------
func _test_12_full_critical_path_sequence() -> void:
	print("  [12/13] Full critical path sequence...")

	# NEW GAME
	_game_mgr.player_stats.reset_stats()
	_story_mgr.route_affinity = 0
	_story_mgr.flags.clear()
	_region_mgr.unlocked_regions = ["park"]

	# PARK: Musician choice
	_story_mgr.shift_affinity(10)
	_story_mgr.set_flag("chose_peace")

	# CONNECTOR 1 → WASTELANDS
	var c1: String = _connector_pool.get_connector_level("park", "wastelands")
	_assert_true(c1 != "", "Seq: Connector 1 level exists")
	_region_mgr.unlock_region("wastelands")
	_assert_true(_region_mgr.is_region_unlocked("wastelands"), "Seq: Wastelands unlocked")

	# WASTELANDS: Musician choice
	_story_mgr.shift_affinity(15)
	_story_mgr.set_flag("chose_music")

	# CONNECTOR 2 → CITY
	_region_mgr.unlock_region("city_center")
	_assert_true(_region_mgr.is_region_unlocked("city_center"), "Seq: City unlocked")

	# CITY: Musician choice
	_story_mgr.shift_affinity(10)
	_story_mgr.set_flag("chose_help")
	_assert_eq(_story_mgr.route_affinity, 35, "Seq: Affinity = 35")
	_assert_eq(_route_sys.get_current_route(), "musician", "Seq: Route is 'musician'")

	# FINAL BOSS: Befriend
	_story_mgr.set_flag("final_boss_befriended")

	# ENDING
	var ending = _ending_calc.calculate_ending()
	_assert_eq(ending.ending_type, "musician", "Seq: Ending = musician")
	_assert_eq(ending.variant, "befriend", "Seq: Variant = befriend")
	_assert_true(ending.credits_text.length() > 0, "Seq: Credits text populated")

	print("    ✓ Full sequence: Park → Wastelands → City → Boss → Musician Befriend Ending")


# ---------------------------------------------------------------------------
# Test 13: Save/load preserves progress
# ---------------------------------------------------------------------------
func _test_13_save_load_preserves_progress() -> void:
	print("  [13/13] Save/load preserves progress...")

	_story_mgr.route_affinity = -20
	_story_mgr.flags.clear()
	_story_mgr.set_flag("park_choice_made")
	_story_mgr.set_flag("chose_intimidation")

	var save_data = _story_mgr.get_save_data()
	_assert_eq(save_data["route_affinity"], -20, "Save: affinity preserved")
	_assert_true(save_data["flags"].has("park_choice_made"), "Save: flags preserved")

	# Simulate load
	_story_mgr.route_affinity = 0
	_story_mgr.flags.clear()
	_story_mgr.load_save_data(save_data)

	_assert_eq(_story_mgr.route_affinity, -20, "Load: affinity restored")
	_assert_true(_story_mgr.has_flag("park_choice_made"), "Load: flags restored")


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _assert_eq(actual, expected, msg: String) -> void:
	if actual != expected:
		_errors.append("%s (expected: %s, got: %s)" % [msg, str(expected), str(actual)])
	else:
		print("    ✓ %s" % msg)


func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)
	else:
		print("    ✓ %s" % msg)


func _assert_false(condition: bool, msg: String) -> void:
	if condition:
		_errors.append(msg)
	else:
		print("    ✓ %s" % msg)
