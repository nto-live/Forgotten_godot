# scripts/core/place_database.gd
# PlaceDatabase — single source of truth for the 1,000 post-future decline places.
# Loads place data from data/places/post_future_decline_places.json on _ready().
# Registered as an autoload at /root/PlaceDatabase.
extends Node

const DATA_PATH := "res://data/places/post_future_decline_places.json"

## Map of id (int) -> { id, name, category, description, threat_modifier }
var places: Dictionary = {}

## Map of category (String) -> Array of place Dictionaries
var categories: Dictionary = {}


func _ready() -> void:
	_load_from_json()


## Returns a specific place by its integer ID, or an empty Dictionary if not found.
func get_place(place_id: int) -> Dictionary:
	return places.get(place_id, {})


## Returns an Array of all places belonging to the specified category.
func get_places_by_category(category_name: String) -> Array:
	return categories.get(category_name, [])


## Returns a random place from the database.
func get_random_place() -> Dictionary:
	if places.is_empty():
		return {}
	var keys := places.keys()
	var random_key = keys[randi() % keys.size()]
	return places[random_key]


## Returns the total number of places loaded in the database.
func get_total_places_count() -> int:
	return places.size()


## Loads place data from the JSON file at DATA_PATH.
func _load_from_json() -> void:
	if not FileAccess.file_exists(DATA_PATH):
		push_warning("PlaceDatabase: '%s' not found." % DATA_PATH)
		return

	var file := FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_warning("PlaceDatabase: Failed to open '%s'." % DATA_PATH)
		return

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var err := json.parse(json_text)
	if err != OK:
		push_warning("PlaceDatabase: JSON parse error in '%s': %s" % [DATA_PATH, json.get_error_message()])
		return

	var data = json.get_data()
	if not data is Dictionary or not data.has("places"):
		push_warning("PlaceDatabase: Invalid format in '%s'." % DATA_PATH)
		return

	_parse_place_entries(data["places"])


func _parse_place_entries(entries: Array) -> void:
	places.clear()
	categories.clear()

	for entry in entries:
		if not entry is Dictionary:
			continue

		var place_id = int(entry.get("id", 0))
		if place_id <= 0:
			continue

		var record := {
			"id": place_id,
			"name": str(entry.get("name", "")),
			"category": str(entry.get("category", "")),
			"description": str(entry.get("description", "")),
			"threat_modifier": float(entry.get("threat_modifier", 1.0))
		}

		places[place_id] = record

		var cat_name: String = record["category"]
		if not categories.has(cat_name):
			categories[cat_name] = []
		categories[cat_name].append(record)

	print("[PlaceDatabase] Successfully loaded %d post-future decline places." % places.size())
