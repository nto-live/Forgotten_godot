# scripts/core/leg_registry.gd
# LegRegistry — loads leg descriptors from data/legs/legs.json.
# Falls back to hardcoded constants if the JSON file is missing or malformed.
# Registered as an autoload at /root/LegRegistry.
extends Node

const DATA_PATH := "res://data/legs/legs.json"

## Const fallback data used when the JSON file cannot be loaded.
## Primary legs connect the three main overworld regions (City → Wasteland → Dilapidated City).
## Secret legs connect to hidden side-regions (Broken Ski Slope, Drive-In Theater).
const FALLBACK_LEGS: Array[Dictionary] = [
	# --- Primary progression legs ---
	{
		"leg_id": "city_wasteland_pass",
		"scene_path": "res://scenes/legs/leg_city_wasteland_pass.tscn",
		"endpoints": [
			{ "name": "entrance_west", "region": "city_center", "anchor": "random_city_entrance" },
			{ "name": "entrance_east", "region": "wasteland", "anchor": "wasteland_border" }
		],
		"source_region": "city_center",
		"dest_region": "wasteland",
		"unlock_condition": ""
	},
	{
		"leg_id": "wasteland_boss_pass",
		"scene_path": "res://scenes/legs/leg_wasteland_boss_pass.tscn",
		"endpoints": [
			{ "name": "entrance_west", "region": "wasteland", "anchor": "wasteland_canyon" },
			{ "name": "entrance_east", "region": "dilapidated_city", "anchor": "city_outskirts" }
		],
		"source_region": "wasteland",
		"dest_region": "dilapidated_city",
		"unlock_condition": "quest_complete_gatekeeper_boss"
	},
	# --- Secret region legs ---
	{
		"leg_id": "mountain_road",
		"scene_path": "res://scenes/legs/leg_mountain_road.tscn",
		"endpoints": [
			{ "name": "entrance_west", "region": "city_center", "anchor": "city_junkyard" },
			{ "name": "entrance_east", "region": "broken_ski_slope", "anchor": "slope_base" }
		],
		"source_region": "city_center",
		"dest_region": "broken_ski_slope",
		"unlock_condition": "quest_complete_foundry_boss"
	},
	{
		"leg_id": "country_road",
		"scene_path": "res://scenes/legs/leg_country_road.tscn",
		"endpoints": [
			{ "name": "entrance_west", "region": "city_center", "anchor": "city_shipyard" },
			{ "name": "entrance_east", "region": "drive_in_theater", "anchor": "lot_perimeter" }
		],
		"source_region": "city_center",
		"dest_region": "drive_in_theater",
		"unlock_condition": "quest_complete_marshal_gentry_lost_and_found"
	},
	{
		"leg_id": "lift_cable",
		"scene_path": "res://scenes/legs/leg_lift_cable.tscn",
		"endpoints": [
			{ "name": "entrance_north", "region": "broken_ski_slope", "anchor": "summit_lifthouse" },
			{ "name": "entrance_south", "region": "drive_in_theater", "anchor": "screen_tower" }
		],
		"source_region": "broken_ski_slope",
		"dest_region": "drive_in_theater",
		"unlock_condition": "has_item_lift_cable_generator_part AND has_item_lift_cable_projector_motor"
	}
]

## All loaded leg descriptors keyed by leg_id.
var _descriptors: Dictionary = {}


func _ready() -> void:
	_load_from_json()
	if _descriptors.is_empty():
		_load_fallback()


## Returns the LegDescriptor for the given leg_id, or null if not found.
func get_descriptor(leg_id: String):
	return _descriptors.get(leg_id, null)


## Returns all registered leg_ids.
func get_all_leg_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in _descriptors.keys():
		ids.append(key)
	return ids


## Returns true if the given leg_id is registered.
func has_leg(leg_id: String) -> bool:
	return _descriptors.has(leg_id)


## Attempts to load leg data from the JSON file at DATA_PATH.
func _load_from_json() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		push_warning("LegRegistry: '%s' not found, using fallback." % DATA_PATH)
		return

	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_warning("LegRegistry: Failed to open '%s'." % DATA_PATH)
		return

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		push_warning("LegRegistry: JSON parse error in '%s': %s" % [DATA_PATH, json.get_error_message()])
		return

	var data = json.get_data()
	if not data is Dictionary or not data.has("legs"):
		push_warning("LegRegistry: Invalid format in '%s'." % DATA_PATH)
		return

	_parse_leg_entries(data["legs"])


## Parses an array of leg entry dictionaries into LegDescriptor instances.
func _parse_leg_entries(entries: Array) -> void:
	for entry in entries:
		if not entry is Dictionary or not entry.has("leg_id"):
			push_warning("LegRegistry: Skipping invalid leg entry.")
			continue

		var desc := LegDescriptor.new()
		desc.leg_id = entry.get("leg_id", "")
		desc.scene_path = entry.get("scene_path", "")
		desc.source_region = entry.get("source_region", "")
		desc.dest_region = entry.get("dest_region", "")
		desc.unlock_condition = entry.get("unlock_condition", "")

		# Parse endpoints array
		var endpoints_data = entry.get("endpoints", [])
		var endpoints_arr: Array[Dictionary] = []
		for ep in endpoints_data:
			if ep is Dictionary:
				endpoints_arr.append(ep)
		desc.endpoints = endpoints_arr

		_descriptors[desc.leg_id] = desc


## Loads the const fallback data when JSON is unavailable.
func _load_fallback() -> void:
	_parse_leg_entries(FALLBACK_LEGS)
