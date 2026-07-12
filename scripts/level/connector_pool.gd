# scripts/level/connector_pool.gd
# ConnectorLevelPool — manages pools of side-scroller levels that connect
# overworld regions. Randomly selects levels from the pool, tracking which
# have been played to provide variety.
extends Node

## Level pools keyed by "from_region->to_region" connection string.
## Each entry is an Array of scene paths (String).
var _level_pools: Dictionary = {
	"park->wastelands": [
		"res://scenes/levels/connector_park_wastelands_01.tscn",
		"res://scenes/levels/connector_park_wastelands_02.tscn",
		"res://scenes/levels/connector_park_wastelands_03.tscn",
	],
	"wastelands->city_center": [
		"res://scenes/levels/connector_wastelands_city_01.tscn",
		"res://scenes/levels/connector_wastelands_city_02.tscn",
		"res://scenes/levels/connector_wastelands_city_03.tscn",
	],
}

## Tracks which levels have been played per connection. Keyed by connection string.
var played_levels: Dictionary = {}


## Returns a random connector level scene path for the given region connection.
## Prefers unplayed levels for variety. Returns empty string if no pool exists.
func get_connector_level(from_region: String, to_region: String) -> String:
	var connection_key := from_region + "->" + to_region
	var pool: Array = _level_pools.get(connection_key, [])
	if pool.is_empty():
		push_warning("ConnectorLevelPool: No pool defined for '%s'." % connection_key)
		return ""

	# Get or create the played list for this connection.
	if not played_levels.has(connection_key):
		played_levels[connection_key] = []

	var played: Array = played_levels[connection_key]

	# Find unplayed levels first for variety.
	var unplayed: Array = []
	for level_path in pool:
		if level_path not in played:
			unplayed.append(level_path)

	# If all have been played, reset the played list and pick from full pool.
	if unplayed.is_empty():
		played.clear()
		unplayed = pool.duplicate()

	# Pick a random level from the unplayed set.
	var selected: String = unplayed[randi() % unplayed.size()]
	played.append(selected)

	return selected


## Returns the list of played levels for a given connection (for save/load).
func get_played_levels() -> Dictionary:
	return played_levels.duplicate(true)


## Restores played level history from save data.
func load_played_levels(data: Dictionary) -> void:
	played_levels.clear()
	for key in data.keys():
		var arr: Array = data[key]
		played_levels[key] = arr.duplicate()
