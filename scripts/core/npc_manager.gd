extends Node
## Manages all active NPCs in the current scene.
## Provides NPC lookup, schedule ticking, and registration.
## Autoload — accessible globally as NPCManager.

signal npc_registered(id: String)
signal npc_unregistered(id: String)
signal npc_schedule_changed(id: String)

## Registry of active NPCs keyed by npc_id.
var _registry: Dictionary = {}

## Current game time (0.0 - 24.0 hours). Updated externally or via tick.
var game_time: float = 8.0

## Time scale: how many game-hours pass per real second.
var time_scale: float = 0.01


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	# Advance game time
	game_time += delta * time_scale
	if game_time >= 24.0:
		game_time -= 24.0

	# Tick schedules for all registered NPCs
	_tick_schedules()


# ---------------------------------------------------------------------------
# Registry
# ---------------------------------------------------------------------------

## Registers an NPC node by its npc_id. Called by NPCBase on _ready.
func register_npc(npc_id: String, npc_node: Node2D) -> void:
	if npc_id.is_empty():
		return
	_registry[npc_id] = npc_node
	npc_registered.emit(npc_id)


## Unregisters an NPC (e.g., when leaving the scene).
func unregister_npc(npc_id: String) -> void:
	if _registry.has(npc_id):
		_registry.erase(npc_id)
		npc_unregistered.emit(npc_id)


## Returns the NPC node for the given ID, or null if not found.
func get_npc(id: String) -> Node2D:
	return _registry.get(id, null)


## Returns all registered NPC IDs.
func get_all_npc_ids() -> Array:
	return _registry.keys()


## Returns the number of registered NPCs.
func get_npc_count() -> int:
	return _registry.size()


## Clears the entire registry. Called on scene transitions.
func clear_registry() -> void:
	_registry.clear()


# ---------------------------------------------------------------------------
# Schedule Ticking
# ---------------------------------------------------------------------------

## Ticks schedules for all registered NPCs that have schedule data.
func _tick_schedules() -> void:
	var to_remove: Array[String] = []
	for npc_id: String in _registry:
		var npc = _registry[npc_id]
		if npc == null or not is_instance_valid(npc):
			to_remove.append(npc_id)
			continue
		if npc.has_method("update_schedule"):
			npc.update_schedule(game_time)
	
	for npc_id in to_remove:
		_registry.erase(npc_id)


## Forces a schedule update for a specific NPC (e.g., after event trigger).
func force_schedule_update(npc_id: String) -> void:
	var npc = _registry.get(npc_id, null)
	if npc and is_instance_valid(npc) and npc.has_method("update_schedule"):
		npc.update_schedule(game_time)
	npc_schedule_changed.emit(npc_id)


## Sets the game time directly (useful for time-skip events).
func set_game_time(time: float) -> void:
	game_time = fmod(time, 24.0)
	# Force all NPCs to update their schedules
	for npc_id: String in _registry:
		force_schedule_update(npc_id)
