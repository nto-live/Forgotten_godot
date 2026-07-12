extends Node
## Central story state controller. Tracks route affinity and story flags.
## Autoload — accessible globally as StoryManager.

signal affinity_changed(new_value: int)
signal flag_set(flag_name: String)
signal route_determined

## Route affinity score: -100 (full Mobster) to +100 (full Musician).
var route_affinity: int = 0

## Dictionary of story flags (String -> bool). Tracks key events that have occurred.
var flags: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Shifts route affinity by the given amount, clamped to [-100, 100].
func shift_affinity(amount: int) -> void:
	var old_value := route_affinity
	route_affinity = clampi(route_affinity + amount, -100, 100)
	if route_affinity != old_value:
		affinity_changed.emit(route_affinity)


## Sets a story flag to true and emits the flag_set signal.
func set_flag(flag_name: String) -> void:
	flags[flag_name] = true
	flag_set.emit(flag_name)


## Returns true if the given story flag has been set.
func has_flag(flag_name: String) -> bool:
	return flags.get(flag_name, false)


## Returns the current route affinity value.
func get_affinity() -> int:
	return route_affinity


## Returns all story data for saving.
func get_save_data() -> Dictionary:
	return {
		"route_affinity": route_affinity,
		"flags": flags.duplicate(),
	}


## Loads story data from a save.
func load_save_data(data: Dictionary) -> void:
	route_affinity = int(data.get("route_affinity", 0))
	flags = data.get("flags", {}).duplicate()
