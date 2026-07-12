# scripts/core/leg_manager.gd
# LegManager — owns traversal leg state and drives leg transitions.
# Registered as an autoload. Manages entry/exit, unlock checks, and per-leg persistence.
extends Node

signal leg_entered(leg_id: String, inbound_direction: String)
signal leg_exited(leg_id: String, dest_region: String, anchor: String)
signal stage_completed(stage_id: String)
signal secret_found(stage_id: String, secret_id: String)

## Currently active leg identifier. Empty when on overworld.
var current_leg_id: String = ""

## Per-leg persistent state: leg_id -> LegState dictionary.
## LegState: { unlocked: bool, crossed_w_to_e: bool, crossed_e_to_w: bool,
##             encounters_cleared: Array[String], caches_looted: Array[String],
##             roadblocks_broken: Array[String], save_point_used: bool }
var leg_states: Dictionary = {}

## Stage definitions loaded from data/stages/. stage_id -> StageDefinition.
var _stage_definitions: Dictionary = {}

## Stage progress tracking.
var stages_completed: Array[String] = []
var secrets_found: Dictionary = {}  # stage_id -> Array[String] of secret_ids
var bosses_defeated: Array[String] = []

## The inbound direction for the current leg traversal.
var _inbound_direction: String = ""

## Reference to the active LegDescriptor while inside a leg.
var _active_descriptor = null

## Cached reference to the player node while inside a leg (for death signal).
var _player_ref: WeakRef = WeakRef.new()


func _ready() -> void:
	# Listen for new nodes so we can connect to the player's died signal inside legs.
	get_tree().node_added.connect(_on_node_added)
	_load_stage_definitions()


## When a player node enters the tree while a leg is active, connect to its died signal.
func _on_node_added(node: Node) -> void:
	if current_leg_id.is_empty():
		return
	if node is PlayerSideScroller:
		_connect_player_death(node)


## Attempt to enter a leg. Returns true if entry succeeded, false if blocked.
## inbound_direction: "west", "east", "north", or "south" — the side the player enters from.
func enter_leg(leg_id: String, inbound_direction: String) -> bool:
	var descriptor = get_descriptor(leg_id)
	if descriptor == null:
		push_error("LegManager: Unknown leg_id '%s'." % leg_id)
		return false

	# Evaluate unlock condition
	if not _evaluate_unlock(descriptor.unlock_condition):
		_show_locked_message(leg_id, descriptor.unlock_condition)
		return false

	# Initialize leg state if first visit
	if not leg_states.has(leg_id):
		leg_states[leg_id] = _create_default_leg_state()

	current_leg_id = leg_id
	_inbound_direction = inbound_direction
	_active_descriptor = descriptor

	# Authorize region manager for the scene change
	var region_manager = get_node_or_null("/root/OverworldRegionManager")
	if region_manager:
		region_manager.authorize_transition()

	# Load the leg scene
	var scene_resource := load(descriptor.scene_path)
	if scene_resource == null:
		push_error("LegManager: Failed to load leg scene at '%s'." % descriptor.scene_path)
		current_leg_id = ""
		return false

	get_tree().change_scene_to_packed(scene_resource)
	leg_entered.emit(leg_id, inbound_direction)

	# Mirror state to GameManager for global access.
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "current_leg_id" in game_mgr:
		game_mgr.current_leg_id = leg_id

	return true


## Exit the current leg to a region. Called when the player reaches the opposite endpoint.
## side: the exit side ("west", "east", "north", "south").
func exit_leg_to_region(side: String) -> void:
	if current_leg_id.is_empty() or _active_descriptor == null:
		push_error("LegManager: exit_leg_to_region called but no leg is active.")
		return

	# Mark crossing direction
	var state: Dictionary = leg_states.get(current_leg_id, {})
	match _inbound_direction:
		"west":
			state["crossed_w_to_e"] = true
		"east":
			state["crossed_e_to_w"] = true
		"north":
			state["crossed_n_to_s"] = true
		"south":
			state["crossed_s_to_n"] = true
	leg_states[current_leg_id] = state

	# Determine destination region and anchor from endpoints
	var dest_region := ""
	var anchor := ""
	for endpoint in _active_descriptor.endpoints:
		if endpoint.get("name", "") == ("entrance_" + side):
			continue  # Skip the side we're exiting from — we want the OTHER endpoint's region
		dest_region = endpoint.get("region", "")
		anchor = endpoint.get("anchor", "")
		break

	# If we couldn't find it by exclusion, use dest_region from descriptor
	if dest_region.is_empty():
		if _inbound_direction in ["west", "north"]:
			dest_region = _active_descriptor.dest_region
		else:
			dest_region = _active_descriptor.source_region

	var exited_leg_id := current_leg_id
	current_leg_id = ""
	_active_descriptor = null
	_inbound_direction = ""
	_player_ref = WeakRef.new()

	# Clear leg state on GameManager.
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "current_leg_id" in game_mgr:
		game_mgr.current_leg_id = ""

	# Transition to the destination region
	var region_manager = get_node_or_null("/root/OverworldRegionManager")
	if region_manager:
		region_manager.authorize_transition()
		region_manager.enter_region(dest_region, anchor)

	leg_exited.emit(exited_leg_id, dest_region, anchor)


## Returns true if fast travel is enabled for this leg (both directions crossed).
func is_fast_travel_enabled(leg_id: String) -> bool:
	var state: Dictionary = leg_states.get(leg_id, {})
	var horizontal = state.get("crossed_w_to_e", false) and state.get("crossed_e_to_w", false)
	var vertical = state.get("crossed_n_to_s", false) and state.get("crossed_s_to_n", false)
	return horizontal or vertical


## Returns true if the player is currently inside a leg.
func is_in_leg() -> bool:
	return not current_leg_id.is_empty()


## Get the inbound entrance anchor name for respawn-on-death.
func get_inbound_entrance() -> String:
	return "entrance_" + _inbound_direction


## Mark a one-time encounter as cleared in the current leg.
func mark_encounter_cleared(encounter_id: String) -> void:
	if current_leg_id.is_empty():
		return
	var state: Dictionary = leg_states.get(current_leg_id, {})
	var cleared: Array = state.get("encounters_cleared", [])
	if not cleared.has(encounter_id):
		cleared.append(encounter_id)
		state["encounters_cleared"] = cleared
		leg_states[current_leg_id] = state


## Check if a one-time encounter has been cleared in a given leg.
func is_encounter_cleared(leg_id: String, encounter_id: String) -> bool:
	var state: Dictionary = leg_states.get(leg_id, {})
	var cleared: Array = state.get("encounters_cleared", [])
	return cleared.has(encounter_id)


## Mark a cache as looted in the current leg.
func mark_cache_looted(cache_id: String) -> void:
	if current_leg_id.is_empty():
		return
	var state: Dictionary = leg_states.get(current_leg_id, {})
	var looted: Array = state.get("caches_looted", [])
	if not looted.has(cache_id):
		looted.append(cache_id)
		state["caches_looted"] = looted
		leg_states[current_leg_id] = state


## Look up a LegDescriptor by leg_id from the registry.
func get_descriptor(leg_id: String):
	var registry_node = get_node_or_null("/root/LegRegistry")
	if registry_node and registry_node.has_method("get_descriptor"):
		return registry_node.get_descriptor(leg_id)
	push_warning("LegManager: No registry found for leg_id '%s'." % leg_id)
	return null


func _evaluate_unlock(condition: String) -> bool:
	if condition.is_empty():
		return true

	# Delegate to DialogueManager's condition evaluator
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		return dialogue_mgr.evaluate_condition(condition)

	# Fallback: check PlayerStats for has_item conditions
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and condition.begins_with("has_item_"):
		var item_id := condition.substr(9)  # strip "has_item_"
		if player_stats.has_method("has_item"):
			return player_stats.has_item(item_id)

	push_warning("LegManager: Cannot evaluate unlock condition '%s'." % condition)
	return false


func _show_locked_message(leg_id: String, condition: String) -> void:
	# Show a player-facing message explaining why the leg is locked
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		var msg := "The path ahead is blocked."
		match leg_id:
			"lift_cable":
				msg = "The cable's broken... You need both the generator part and the projector motor to restore power."
			"mountain_road":
				msg = "The mountain road is sealed. The foundry boss still controls the pass."
			"country_road":
				msg = "The marshal's lost-and-found cart blocks the road. Complete his quest first."
		dialogue_ui.show_message(msg)
	else:
		push_warning("LegManager: Leg '%s' is locked (condition: %s)." % [leg_id, condition])


## Connect to the player's died signal to override respawn while inside a leg.
func _connect_player_death(player: Node) -> void:
	if not player.has_signal("died"):
		return
	# Avoid duplicate connections
	if player.died.is_connected(_on_player_died_in_leg):
		return
	player.died.connect(_on_player_died_in_leg)
	_player_ref = weakref(player)


## Called when the player dies inside a leg. Overrides the default respawn behavior
## to return the player to the inbound entrance of the leg instead of the title screen.
func _on_player_died_in_leg() -> void:
	if current_leg_id.is_empty():
		return

	# Wait a brief moment for the death animation, then reload the leg scene
	# at the inbound entrance. This overrides the default defeat screen behavior.
	var tree := get_tree()
	tree.paused = false

	# Reload the current leg scene — the player will spawn at the inbound entrance
	# because current_leg_id and _inbound_direction are preserved.
	if _active_descriptor and not _active_descriptor.scene_path.is_empty():
		tree.change_scene_to_file(_active_descriptor.scene_path)
	else:
		# Fallback: reload current scene (same as default retry behavior)
		tree.reload_current_scene()


func _create_default_leg_state() -> Dictionary:
	return {
		"unlocked": true,
		"crossed_w_to_e": false,
		"crossed_e_to_w": false,
		"crossed_n_to_s": false,
		"crossed_s_to_n": false,
		"encounters_cleared": [],
		"caches_looted": [],
		"roadblocks_broken": [],
		"save_point_used": false
	}


# ---------------------------------------------------------------------------
# Stage Registry
# ---------------------------------------------------------------------------

## Load all StageDefinition resources from data/stages/.
func _load_stage_definitions() -> void:
	var dir := DirAccess.open("res://data/stages/")
	if dir == null:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".tres"):
			var res := load("res://data/stages/" + file_name)
			if res and res.get("id") != null:
				_stage_definitions[res.id] = res
		file_name = dir.get_next()
	dir.list_dir_end()


## Returns all stage definitions whose theme matches the given region.
func get_stages_by_region(region: String) -> Array:
	var results: Array = []
	for stage in _stage_definitions.values():
		if stage.theme == region or stage.connector_from == region or stage.connector_to == region:
			results.append(stage)
	return results


## Returns connector stages that link from one region to another.
func get_connector_stages(from: String, to: String) -> Array:
	var results: Array = []
	for stage in _stage_definitions.values():
		if stage.is_connector and stage.connector_from == from and stage.connector_to == to:
			results.append(stage)
	return results


## Returns completion data for a given stage.
func get_stage_completion(stage_id: String) -> Dictionary:
	var stage = _stage_definitions.get(stage_id)
	var total_secrets = stage.secret_count if stage else 0
	var found: Array = secrets_found.get(stage_id, [])
	return {
		"completed": stages_completed.has(stage_id),
		"secrets_found": found.size(),
		"secrets_total": total_secrets,
		"boss_defeated": bosses_defeated.has(stage_id),
	}


## Mark a stage as completed.
func mark_stage_completed(stage_id: String) -> void:
	if not stages_completed.has(stage_id):
		stages_completed.append(stage_id)
		stage_completed.emit(stage_id)


## Register a secret discovery within a stage.
func mark_secret_found(stage_id: String, secret_id: String) -> void:
	if not secrets_found.has(stage_id):
		secrets_found[stage_id] = []
	var found: Array = secrets_found[stage_id]
	if not found.has(secret_id):
		found.append(secret_id)
		secrets_found[stage_id] = found
		secret_found.emit(stage_id, secret_id)


## Mark a boss as defeated for a given stage.
func mark_boss_defeated(stage_id: String) -> void:
	if not bosses_defeated.has(stage_id):
		bosses_defeated.append(stage_id)
