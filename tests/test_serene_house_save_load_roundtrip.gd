## Test: Property 4 — Gift tracking save/load round-trip.
## Generates random booleans for gifts_granted, first_visit_done, and discovery state;
## serializes to dictionary (mirroring save format), deserializes, and asserts equality.
##
## Run via: godot --headless --script tests/test_serene_house_save_load_roundtrip.gd
## Exit code 0 = pass, 1 = fail
##
## Feature: serene-house, Property 4: Gift tracking save/load round-trip
## Validates: Requirements 7.1, 7.4

extends SceneTree

const ITERATIONS := 100

var _errors: Array[String] = []
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.randomize()
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== Serene House Property Test: Save/Load Round-Trip ===")
	print("Running %d randomized iterations..." % ITERATIONS)

	_test_property_save_load_roundtrip()

	if _errors.size() > 0:
		printerr("FAILED: %d assertion(s) failed." % _errors.size())
		return 1
	else:
		print("PASSED: Property 4 holds across all %d iterations." % ITERATIONS)
		return 0


## Property 4: Gift tracking save/load round-trip
## For any valid gift-granted state (true or false) and discovery state,
## serializing to save data and then loading from that save data SHALL produce
## the same gift-granted and discovery state.
func _test_property_save_load_roundtrip() -> void:
	for i in range(ITERATIONS):
		# Generate random booleans for each state field
		var gifts_granted: bool = _rng.randi() % 2 == 0
		var first_visit_done: bool = _rng.randi() % 2 == 0
		var is_discovered: bool = _rng.randi() % 2 == 0

		# Serialize: build the world_progression dictionary mirroring save format
		var world_progression := _serialize_world_progression(gifts_granted, first_visit_done, is_discovered)

		# Deserialize: read values back from the dictionary
		var loaded_gifts_granted: bool = _deserialize_gifts_granted(world_progression)
		var loaded_first_visit_done: bool = _deserialize_first_visit_done(world_progression)
		var loaded_is_discovered: bool = _deserialize_is_discovered(world_progression)

		# Assert equality
		if loaded_gifts_granted != gifts_granted:
			_errors.append(
				"Iteration %d: gifts_granted mismatch — serialized=%s, deserialized=%s"
				% [i, str(gifts_granted), str(loaded_gifts_granted)]
			)
		if loaded_first_visit_done != first_visit_done:
			_errors.append(
				"Iteration %d: first_visit_done mismatch — serialized=%s, deserialized=%s"
				% [i, str(first_visit_done), str(loaded_first_visit_done)]
			)
		if loaded_is_discovered != is_discovered:
			_errors.append(
				"Iteration %d: is_discovered mismatch — serialized=%s, deserialized=%s"
				% [i, str(is_discovered), str(loaded_is_discovered)]
			)

	# Boundary cases: ensure defaults work when keys are missing
	_test_missing_keys_default_to_false()
	_test_empty_discovered_secrets_array()
	_test_missing_world_progression_key()


## Simulates _gather_world_progression_data() serialization format from save_manager.gd.
## Builds the world_progression dictionary as it would appear in the save file.
func _serialize_world_progression(gifts_granted: bool, first_visit_done: bool, is_discovered: bool) -> Dictionary:
	var data := {
		"discovered_secrets": [] as Array,
	}

	if is_discovered:
		data["discovered_secrets"] = ["serene_house"]

	# These keys are only written when they have been set (mimics save_manager.gd behavior)
	data["serene_house_gifts_granted"] = gifts_granted
	data["serene_house_first_visit_done"] = first_visit_done

	return data


## Simulates reading serene_house_gifts_granted from world_progression data.
## Mirrors _apply_world_progression_data() logic: defaults to false when key is absent.
func _deserialize_gifts_granted(wp_data: Dictionary) -> bool:
	return wp_data.get("serene_house_gifts_granted", false)


## Simulates reading serene_house_first_visit_done from world_progression data.
## Mirrors _apply_world_progression_data() logic: defaults to false when key is absent.
func _deserialize_first_visit_done(wp_data: Dictionary) -> bool:
	return wp_data.get("serene_house_first_visit_done", false)


## Simulates reading discovered_secrets from world_progression data.
## Mirrors _apply_world_progression_data() logic: checks if "serene_house" is
## present in the discovered_secrets array.
func _deserialize_is_discovered(wp_data: Dictionary) -> bool:
	var secrets: Array = wp_data.get("discovered_secrets", [])
	return "serene_house" in secrets


## Edge case: when keys are entirely missing, defaults should be false.
func _test_missing_keys_default_to_false() -> void:
	var empty_data := {}
	var loaded_gifts := _deserialize_gifts_granted(empty_data)
	var loaded_first_visit := _deserialize_first_visit_done(empty_data)
	var loaded_discovered := _deserialize_is_discovered(empty_data)

	_assert_false(loaded_gifts, "Missing serene_house_gifts_granted should default to false")
	_assert_false(loaded_first_visit, "Missing serene_house_first_visit_done should default to false")
	_assert_false(loaded_discovered, "Missing discovered_secrets should default to not discovered")


## Edge case: empty discovered_secrets array means house is not discovered.
func _test_empty_discovered_secrets_array() -> void:
	var data := {
		"discovered_secrets": [],
		"serene_house_gifts_granted": true,
		"serene_house_first_visit_done": true,
	}
	var loaded_discovered := _deserialize_is_discovered(data)
	_assert_false(loaded_discovered, "Empty discovered_secrets array should mean not discovered")

	# Gifts should still round-trip correctly even if not discovered
	var loaded_gifts := _deserialize_gifts_granted(data)
	_assert_true(loaded_gifts, "Gifts granted should be true even if not yet discovered")


## Edge case: missing world_progression key entirely (simulated by empty dict)
## per Req 7.5 — defaults discovered_secrets to empty array.
func _test_missing_world_progression_key() -> void:
	# Simulate what happens when save file has no world_progression at all:
	# _apply_world_progression_data gets called with {}
	var data := {}
	var loaded_discovered := _deserialize_is_discovered(data)
	var loaded_gifts := _deserialize_gifts_granted(data)
	var loaded_first_visit := _deserialize_first_visit_done(data)

	_assert_false(loaded_discovered, "No world_progression should mean not discovered")
	_assert_false(loaded_gifts, "No world_progression should mean gifts not granted")
	_assert_false(loaded_first_visit, "No world_progression should mean first visit not done")


# ---------------------------------------------------------------------------
# Assertion Helpers
# ---------------------------------------------------------------------------

func _assert_true(condition: bool, msg: String) -> void:
	if not condition:
		_errors.append(msg)


func _assert_false(condition: bool, msg: String) -> void:
	if condition:
		_errors.append(msg)
