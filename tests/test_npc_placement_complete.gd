## Test: All batch 1-10 NPCs have placement.json entries.
## This test wraps the existing validate_npc_placement.gd logic and verifies
## that every NPC script in scripts/npc/city_center/ has a corresponding
## entry in data/npcs/placement.json.
##
## Run via: godot --headless --script tests/test_npc_placement_complete.gd
## Exit code 0 = pass, 1 = fail
##
## Validates: Requirements 19.7
## Note: This is equivalent to tests/validate_npc_placement.gd (already exists)

extends SceneTree

var _errors: Array[String] = []


func _init() -> void:
	var result := _run_tests()
	if result != 0:
		for err in _errors:
			printerr("  FAIL: %s" % err)
	quit(result)


func _run_tests() -> int:
	print("=== NPC Placement Completeness Test (batch 1-10) ===")

	var npc_dir := "res://scripts/npc/city_center/"
	var placement_path := "res://data/npcs/placement.json"

	# Collect all .gd filenames (without extension) as expected npc_ids
	var expected_ids: Array[String] = []
	var dir := DirAccess.open(npc_dir)
	if dir == null:
		# If the directory doesn't exist, check if NPCs are in a different location
		print("WARNING: Directory not found: %s" % npc_dir)
		print("Checking alternative NPC locations...")
		npc_dir = "res://scripts/npc/"
		dir = DirAccess.open(npc_dir)
		if dir == null:
			printerr("ERROR: Cannot open NPC directory: " + npc_dir)
			return 1

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".gd"):
			# Skip base classes and utility scripts
			if file_name not in ["npc_base.gd", "shopkeeper_npc.gd", "ally_npc.gd", "shop_inventory_entry.gd"]:
				expected_ids.append(file_name.get_basename())
		file_name = dir.get_next()
	dir.list_dir_end()

	if expected_ids.size() == 0:
		print("WARNING: No NPC scripts found in %s — checking subdirectories" % npc_dir)
		# Try city_center subdirectory
		var cc_dir := DirAccess.open("res://scripts/npc/city_center/")
		if cc_dir:
			cc_dir.list_dir_begin()
			file_name = cc_dir.get_next()
			while file_name != "":
				if not cc_dir.current_is_dir() and file_name.ends_with(".gd"):
					expected_ids.append(file_name.get_basename())
				file_name = cc_dir.get_next()
			cc_dir.list_dir_end()

	# Load placement.json and collect city_center npc_ids
	var file := FileAccess.open(placement_path, FileAccess.READ)
	if file == null:
		printerr("ERROR: Cannot open file: " + placement_path)
		return 1
	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		printerr("ERROR: Failed to parse placement.json: " + json.get_error_message())
		return 1

	var data: Dictionary = json.get_data()
	var placements: Array = data.get("placements", [])

	# Collect ALL registered npc_ids (not just city_center for completeness)
	var registered_ids: Array[String] = []
	var city_center_ids: Array[String] = []
	for placement in placements:
		var npc_id: String = placement.get("npc_id", "")
		registered_ids.append(npc_id)
		if placement.get("region_id", "") == "city_center":
			city_center_ids.append(npc_id)

	# Find missing
	var missing: Array[String] = []
	for npc_id in expected_ids:
		if npc_id not in registered_ids:
			missing.append(npc_id)
	missing.sort()

	# Report
	print("NPC scripts found: %d" % expected_ids.size())
	print("Total placement entries: %d" % registered_ids.size())
	print("City Center placement entries: %d" % city_center_ids.size())

	if missing.size() > 0:
		printerr("VALIDATION FAILED: %d npc_id(s) missing from placement.json:" % missing.size())
		for m in missing:
			printerr("  - %s" % m)
		return 1
	else:
		print("PASSED: All %d NPC scripts have placement.json entries." % expected_ids.size())
		return 0
