# scripts/core/placement_registry.gd
# PlacementRegistry — single source of truth for where every NPC lives.
# Loads placement data from data/npcs/placement.json on _ready().
# Invalid records (missing npc_id, unknown context, dangling region_id) trigger
# push_warning and are skipped — consistent with the tolerant load in dialogue_manager.gd.
# Registered as an autoload at /root/PlacementRegistry.
extends Node

const DATA_PATH := "res://data/npcs/placement.json"

## Valid presence context values accepted from the JSON data.
const VALID_CONTEXTS: Array[String] = ["Overworld", "SideScrollerMission", "OneTimeEncounter", "Leg"]

## npc_id -> { context, region_id, screen_x, screen_y, poi_id, leg_id, sub_area, roles, scene_path }
var placements: Dictionary = {}

## npc_id -> true — tracks resolved one-time encounters.
var resolved_encounters: Dictionary = {}


func _ready() -> void:
	_load_from_json()
	_generate_procedural_placements()


func _generate_procedural_placements() -> void:
	var rng := RandomNumberGenerator.new()
	
	# Generate 1000 procedural NPCs
	for i in range(1, 1001):
		var npc_id := "proc_npc_%d" % i
		rng.seed = hash(npc_id)
		
		# Roles: Ambient, Shopkeeper, QuestGiver, Cursed
		var role_roll := rng.randf()
		var roles: Array = []
		var context := "Overworld"
		
		if role_roll < 0.60:
			roles.append("Ambient")
		elif role_roll < 0.80:
			roles.append("Shopkeeper")
		elif role_roll < 0.95:
			roles.append("QuestGiver")
		else:
			roles.append("Cursed")
		
		# Context: 80% Overworld, 20% SideScrollerMission
		if rng.randf() < 0.2:
			context = "SideScrollerMission"
			
		# Distribute across regions: 50% city_center, 15% broken_ski_slope, 15% drive_in_theater, 10% wasteland, 10% dilapidated_city
		var reg_roll := rng.randf()
		var region_id := "city_center"
		var max_col := 7
		var max_row := 5
		
		if reg_roll < 0.50:
			region_id = "city_center"
			max_col = 7
			max_row = 5
		elif reg_roll < 0.65:
			region_id = "broken_ski_slope"
			max_col = 3
			max_row = 2
		elif reg_roll < 0.80:
			region_id = "drive_in_theater"
			max_col = 2
			max_row = 2
		elif reg_roll < 0.90:
			region_id = "wasteland"
			max_col = 3
			max_row = 2
		else:
			region_id = "dilapidated_city"
			max_col = 3
			max_row = 3
			
		var col := rng.randi_range(0, max_col)
		var row := rng.randi_range(0, max_row)
		
		var record := {
			"npc_id": npc_id,
			"context": context,
			"region_id": region_id,
			"screen_x": col,
			"screen_y": row,
			"poi_id": "poi_proc_%d" % (i % 10),
			"leg_id": "",
			"sub_area": "",
			"roles": roles,
			"scene_path": "res://scripts/npc/procedural_npc.gd",
			"mobile_schedule": [],
		}
		placements[npc_id] = record
		
	# The 1001st NPC is the Destroyer!
	var destroyer_id := "proc_npc_destroyer"
	var dest_record := {
		"npc_id": destroyer_id,
		"context": "Overworld",
		"region_id": "city_center",
		"screen_x": 4,
		"screen_y": 4,
		"poi_id": "",
		"leg_id": "",
		"sub_area": "",
		"roles": ["Destroyer"],
		"scene_path": "res://scripts/npc/procedural_npc.gd",
		"mobile_schedule": [],
	}
	placements[destroyer_id] = dest_record


# ---------------------------------------------------------------------------
# Query Methods
# ---------------------------------------------------------------------------

## Returns an array of placement records for NPCs on the given screen in the given region.
## Only returns Overworld-context NPCs that match the region_id and screen coordinates.
## Mobile NPCs (those with a mobile_schedule) are returned if any of their scheduled
## screens match the queried coordinates.
func get_placements_for_screen(region_id: String, x: int, y: int) -> Array:
	var results: Array = []
	for npc_id in placements:
		var entry: Dictionary = placements[npc_id]
		if entry.get("context", "") != "Overworld":
			continue
		if entry.get("region_id", "") != region_id:
			continue
		# Skip resolved one-time encounters (shouldn't be Overworld, but guard anyway)
		if resolved_encounters.has(npc_id):
			continue

		var schedule: Array = entry.get("mobile_schedule", [])
		if schedule.size() > 0:
			# Mobile NPC — return it if any scheduled screen matches
			var found := false
			for sched in schedule:
				if int(sched.get("screen_x", -1)) == x and int(sched.get("screen_y", -1)) == y:
					found = true
					break
			if found:
				results.append(entry)
		else:
			# Static NPC — match on the single screen_x/screen_y
			if int(entry.get("screen_x", -1)) != x:
				continue
			if int(entry.get("screen_y", -1)) != y:
				continue
			results.append(entry)
	return results


## Returns an array of placement records for NPCs assigned to the given leg.
## Only returns NPCs whose leg_id matches.
func get_placements_for_leg(leg_id: String) -> Array:
	var results: Array = []
	for npc_id in placements:
		var entry: Dictionary = placements[npc_id]
		if entry.get("leg_id", "") != leg_id:
			continue
		if entry.get("leg_id", "") == "":
			continue
		# Skip resolved one-time encounters
		if resolved_encounters.has(npc_id):
			continue
		results.append(entry)
	return results


## Returns an array of placement records for NPCs in a given POI.
func get_placements_for_poi(poi_id: String) -> Array:
	var results: Array = []
	for npc_id in placements:
		var entry: Dictionary = placements[npc_id]
		if entry.get("poi_id", "") != poi_id:
			continue
		if entry.get("poi_id", "") == "":
			continue
		results.append(entry)
	return results


## Returns the placement record for a specific NPC, or an empty Dictionary if not found.
func get_placement(npc_id: String) -> Dictionary:
	return placements.get(npc_id, {})


# ---------------------------------------------------------------------------
# One-Time Encounter Resolution
# ---------------------------------------------------------------------------

## Marks a one-time encounter NPC as resolved. It will no longer spawn.
func mark_resolved(npc_id: String) -> void:
	resolved_encounters[npc_id] = true


## Returns true if the given NPC's one-time encounter has been resolved.
func is_resolved(npc_id: String) -> bool:
	return resolved_encounters.has(npc_id)


# ---------------------------------------------------------------------------
# Save / Load Support
# ---------------------------------------------------------------------------

## Returns resolved encounter state for saving.
func get_save_data() -> Dictionary:
	return {
		"resolved_encounters": resolved_encounters.duplicate(),
	}


## Loads resolved encounter state from a save.
func load_save_data(data: Dictionary) -> void:
	resolved_encounters = data.get("resolved_encounters", {})


# ---------------------------------------------------------------------------
# Data Loading
# ---------------------------------------------------------------------------

## Loads placement data from the JSON file at DATA_PATH.
func _load_from_json() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		push_warning("PlacementRegistry: '%s' not found." % DATA_PATH)
		return

	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_warning("PlacementRegistry: Failed to open '%s'." % DATA_PATH)
		return

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		push_warning("PlacementRegistry: JSON parse error in '%s': %s" % [DATA_PATH, json.get_error_message()])
		return

	var data = json.get_data()
	if not data is Dictionary or not data.has("placements"):
		push_warning("PlacementRegistry: Invalid format in '%s'." % DATA_PATH)
		return

	_parse_placement_entries(data["placements"])


## Parses an array of placement entry dictionaries and validates each one.
## Invalid entries are skipped with a push_warning.
func _parse_placement_entries(entries: Array) -> void:
	var region_registry = get_node_or_null("/root/RegionRegistry")
	var leg_registry = get_node_or_null("/root/LegRegistry")

	for entry in entries:
		if not entry is Dictionary:
			push_warning("PlacementRegistry: Skipping non-dictionary entry.")
			continue

		# Validate npc_id is present
		var npc_id: String = entry.get("npc_id", "")
		if npc_id.is_empty():
			push_warning("PlacementRegistry: Skipping entry with missing npc_id.")
			continue

		# Validate context is a known value
		var context: String = entry.get("context", "")
		if context not in VALID_CONTEXTS:
			push_warning("PlacementRegistry: Skipping '%s' — unknown context '%s'." % [npc_id, context])
			continue

		# Validate region_id references a known region (if provided)
		var region_id: String = entry.get("region_id", "")
		if not region_id.is_empty() and region_registry and not region_registry.has_region(region_id):
			push_warning("PlacementRegistry: Skipping '%s' — dangling region_id '%s'." % [npc_id, region_id])
			continue

		# Validate leg_id references a known leg (if provided)
		var leg_id: String = entry.get("leg_id", "")
		if not leg_id.is_empty() and leg_registry and not leg_registry.has_leg(leg_id):
			push_warning("PlacementRegistry: Skipping '%s' — dangling leg_id '%s'." % [npc_id, leg_id])
			continue

		# Store the validated placement record
		var record := {
			"npc_id": npc_id,
			"context": context,
			"region_id": region_id,
			"screen_x": int(entry.get("screen_x", 0)),
			"screen_y": int(entry.get("screen_y", 0)),
			"poi_id": entry.get("poi_id", ""),
			"leg_id": leg_id,
			"sub_area": entry.get("sub_area", ""),
			"roles": entry.get("roles", []),
			"scene_path": entry.get("scene_path", ""),
			"mobile_schedule": [],
		}

		# Parse mobile_schedule if present (array of {screen_x, screen_y} dicts)
		var schedule_data = entry.get("mobile_schedule", [])
		if schedule_data is Array and schedule_data.size() > 0:
			for sched_entry in schedule_data:
				if sched_entry is Dictionary:
					record["mobile_schedule"].append({
						"screen_x": int(sched_entry.get("screen_x", 0)),
						"screen_y": int(sched_entry.get("screen_y", 0)),
					})

		placements[npc_id] = record
