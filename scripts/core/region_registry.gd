# scripts/core/region_registry.gd
# RegionRegistry — loads region descriptors from data/regions/regions.json.
# Falls back to hardcoded constants if the JSON file is missing or malformed.
# Registered as an autoload at /root/RegionRegistry.
extends Node

const DATA_PATH := "res://data/regions/regions.json"

## Const fallback data used when the JSON file cannot be loaded.
## Mirrors the city_center entry so the game is always playable.
const FALLBACK_REGIONS: Array[Dictionary] = [
	{
		"region_id": "city_center",
		"display_name": "City Center",
		"grid_size": { "w": 8, "h": 6 },
		"scene_path": "res://scenes/overworld.tscn",
		"palette": "city_neutral",
		"default_threat_color": "white",
	}
]

## All loaded region descriptors keyed by region_id.
var _descriptors: Dictionary = {}


func _ready() -> void:
	_load_from_json()
	if _descriptors.is_empty():
		_load_fallback()


## Returns the RegionDescriptor for the given region_id, or null if not found.
func get_descriptor(region_id: String):
	return _descriptors.get(region_id, null)


## Returns all registered region_ids.
func get_all_region_ids() -> Array[String]:
	var ids: Array[String] = []
	for key in _descriptors.keys():
		ids.append(key)
	return ids


## Returns true if the given region_id is registered.
func has_region(region_id: String) -> bool:
	return _descriptors.has(region_id)


## Attempts to load region data from the JSON file at DATA_PATH.
func _load_from_json() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		push_warning("RegionRegistry: '%s' not found, using fallback." % DATA_PATH)
		return

	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_warning("RegionRegistry: Failed to open '%s'." % DATA_PATH)
		return

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		push_warning("RegionRegistry: JSON parse error in '%s': %s" % [DATA_PATH, json.get_error_message()])
		return

	var data = json.get_data()
	if not data is Dictionary or not data.has("regions"):
		push_warning("RegionRegistry: Invalid format in '%s'." % DATA_PATH)
		return

	_parse_region_entries(data["regions"])


## Parses an array of region entry dictionaries into RegionDescriptor instances.
func _parse_region_entries(entries: Array) -> void:
	for entry in entries:
		if not entry is Dictionary or not entry.has("region_id"):
			push_warning("RegionRegistry: Skipping invalid region entry.")
			continue

		var desc := RegionDescriptor.new()
		desc.region_id = entry.get("region_id", "")

		# Support both the design-doc schema (grid_size.w/h, palette, default_threat_color)
		# and the flat schema (width, height, theme_palette, threat_level) for robustness.
		if entry.has("grid_size") and entry["grid_size"] is Dictionary:
			desc.width = int(entry["grid_size"].get("w", 8))
			desc.height = int(entry["grid_size"].get("h", 6))
		else:
			desc.width = int(entry.get("width", 8))
			desc.height = int(entry.get("height", 6))

		desc.theme_palette = entry.get("palette", entry.get("theme_palette", "city_neutral"))
		desc.scene_path = entry.get("scene_path", "res://scenes/overworld.tscn")
		desc.threat_level = entry.get("default_threat_color", entry.get("threat_level", "white"))

		_descriptors[desc.region_id] = desc


## Loads the const fallback data when JSON is unavailable.
func _load_fallback() -> void:
	_parse_region_entries(FALLBACK_REGIONS)
