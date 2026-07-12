class_name ScheduleSystem
extends RefCounted
## Processes NPC schedules and determines movement targets.
## Used by NPCBase to determine where an NPC should be at a given time.

## Event overrides: event_name -> ScheduleEntry
## When an event is active, it takes priority over time-based schedules.
var _event_overrides: Dictionary = {}


## Returns the active schedule entry for the given time and schedule array.
## Checks event overrides first, then falls back to time-based entries.
static func get_active_entry(schedule: Array, game_time: float, event_overrides: Dictionary = {}) -> ScheduleEntry:
	# Check event overrides first
	for event_name: String in event_overrides:
		var entry: ScheduleEntry = event_overrides[event_name]
		if entry:
			return entry

	# Find the time-based entry that covers the current game time
	for i in range(schedule.size()):
		var entry = schedule[i]
		if entry is ScheduleEntry:
			if _time_in_range(game_time, entry.time_start, entry.time_end):
				return entry

	# No matching entry — return null (NPC stays in place)
	return null


## Checks if a given time falls within a start-end range.
## Handles wrap-around (e.g., 22.0 to 6.0 spans midnight).
static func _time_in_range(time: float, start: float, end: float) -> bool:
	if start <= end:
		return time >= start and time < end
	else:
		# Wraps around midnight
		return time >= start or time < end


## Registers an event override that forces an NPC to a specific schedule entry.
func set_event_override(event_name: String, entry: ScheduleEntry) -> void:
	_event_overrides[event_name] = entry


## Removes an event override, returning the NPC to normal schedule.
func clear_event_override(event_name: String) -> void:
	_event_overrides.erase(event_name)


## Clears all event overrides.
func clear_all_overrides() -> void:
	_event_overrides.clear()


## Returns true if any event override is active.
func has_active_override() -> bool:
	return not _event_overrides.is_empty()


## Calculates movement toward a target position at a given speed.
## Returns the new position after moving for delta seconds.
static func move_toward_target(current_pos: Vector2, target_pos: Vector2, speed: float, delta: float) -> Vector2:
	var direction := (target_pos - current_pos).normalized()
	var distance := current_pos.distance_to(target_pos)
	var move_distance := speed * delta

	if move_distance >= distance:
		return target_pos
	else:
		return current_pos + direction * move_distance


## Returns true if the NPC has arrived at the target position (within threshold).
static func has_arrived(current_pos: Vector2, target_pos: Vector2, threshold: float = 4.0) -> bool:
	return current_pos.distance_to(target_pos) <= threshold
