# scripts/npc/city_center/the_cracked_violinist.gd
# The Cracked Violinist — mobile ambient NPC, cycles Town Square screens.
extends "res://scripts/npc/npc_base.gd"

## Schedule: list of screen coordinates this NPC cycles through.
var _schedule: Array[Vector2i] = [Vector2i(4, 2), Vector2i(4, 3), Vector2i(5, 3)]
var _schedule_index: int = 0
var _cycle_timer: float = 0.0
const CYCLE_INTERVAL: float = 120.0  # seconds per location


func _ready() -> void:
	npc_id = "the_cracked_violinist"
	npc_name = "The Cracked Violinist"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	# Determine starting position based on game time so all instances agree
	_schedule_index = int(Time.get_ticks_msec() / 1000.0 / CYCLE_INTERVAL) % _schedule.size()
	super._ready()


func _process(delta: float) -> void:
	super._process(delta)
	_cycle_timer += delta
	if _cycle_timer >= CYCLE_INTERVAL:
		_cycle_timer = 0.0
		_schedule_index = (_schedule_index + 1) % _schedule.size()
		_check_despawn()


## Returns the current scheduled screen coordinate for this NPC.
func get_current_screen() -> Vector2i:
	return _schedule[_schedule_index]


## Returns true if this NPC should appear on the given screen.
func is_on_screen(screen_x: int, screen_y: int) -> bool:
	var current := get_current_screen()
	return current.x == screen_x and current.y == screen_y


## If the NPC has moved to a different screen, remove self from the scene tree.
func _check_despawn() -> void:
	var generator := _find_screen_generator()
	if generator == null:
		return
	var current := get_current_screen()
	if generator.screen_col != current.x or generator.screen_row != current.y:
		queue_free()


## Walk up the tree to find the OverworldScreenGenerator that owns this NPC.
func _find_screen_generator() -> Node:
	var node := get_parent()
	while node != null:
		if node is OverworldScreenGenerator:
			return node
		node = node.get_parent()
	return null
