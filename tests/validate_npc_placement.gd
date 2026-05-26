## Validation script: Ensures every batch-1-10 NPC script in scripts/npc/city_center/
## has a corresponding entry in data/npcs/placement.json.
##
## Run via: godot --headless --script tests/validate_npc_placement.gd
## Exit code 0 = pass, 1 = fail (missing npc_ids printed to stdout)
##
## Validates: Requirements 19.7

extends SceneTree

func _init() -> void:
	var result := _validate()
	quit(result)

func _validate() -> int:
	var npc_dir := "res://scripts/npc/city_center/"
	var placement_path := "res://data/npcs/placement.json"

	# Collect all .gd filenames (without extension) as expected npc_ids
	var expected_ids: Array[String] = []
	var dir := DirAccess.open(npc_dir)
	if dir == null:
		printerr("ERROR: Cannot open directory: " + npc_dir)
		return 1
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".gd"):
			expected_ids.append(file_name.get_basename())
		file_name = dir.get_next()
	dir.list_dir_end()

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
	var registered_ids: Array[String] = []
	for placement in placements:
		if placement.get("region_id", "") == "city_center":
			registered_ids.append(placement.get("npc_id", ""))

	# Find missing
	var missing: Array[String] = []
	for npc_id in expected_ids:
		if npc_id not in registered_ids:
			missing.append(npc_id)
	missing.sort()

	# Report
	print("=== NPC Placement Validation (batch 1-10, city_center) ===")
	print("NPC scripts found: %d" % expected_ids.size())
	print("Placement entries found: %d" % registered_ids.size())

	if missing.size() > 0:
		printerr("VALIDATION FAILED: %d npc_id(s) missing from placement.json:" % missing.size())
		for m in missing:
			printerr("  - %s" % m)
		return 1
	else:
		print("VALIDATION PASSED: All %d NPCs have placement.json entries." % expected_ids.size())
		return 0
