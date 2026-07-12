class_name ScheduleEntry
extends Resource
## A single schedule entry defining where an NPC should be at a given time.

@export var time_start: float = 0.0  ## Game time (0.0 - 24.0)
@export var time_end: float = 24.0
@export var location: Vector2 = Vector2.ZERO  ## Target position
@export var activity: String = "idle"  ## "idle", "patrol", "work", "sleep"
@export var event_trigger: String = ""  ## Optional: override on event
