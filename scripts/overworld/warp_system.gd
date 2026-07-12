# scripts/overworld/warp_system.gd
# WarpSystem — manages fast-travel warp points across the overworld.
# Tracks discovered warp locations and handles warp transitions.
# Can be used as an autoload or attached to the overworld scene.
extends Node

## Emitted when a new warp point is discovered by the player.
signal warp_discovered(location_id: String)

## Emitted when the player initiates a warp to a destination.
signal warp_initiated(destination_id: String)

## All warp points the player has discovered so far.
var discovered_warps: Array[String] = []

## Warp point metadata keyed by location_id.
## Each entry: { "display_name": String, "region": String, "position": Vector2 }
var _warp_data: Dictionary = {}

## Reference to the transition overlay (created on first use).
var _transition_overlay: ColorRect = null


## Register a warp point as discovered. Does nothing if already known.
func discover_warp(location_id: String, display_name: String = "", region: String = "", world_position: Vector2 = Vector2.ZERO) -> void:
	if location_id in discovered_warps:
		return
	discovered_warps.append(location_id)
	_warp_data[location_id] = {
		"display_name": display_name if display_name != "" else location_id,
		"region": region,
		"position": world_position,
	}
	warp_discovered.emit(location_id)


## Returns the list of all discovered warp location IDs.
func get_available_warps() -> Array:
	return discovered_warps.duplicate()


## Returns metadata for a specific warp point, or empty dict if not found.
func get_warp_data(location_id: String) -> Dictionary:
	return _warp_data.get(location_id, {})


## Initiate a warp to the given destination. Plays a fade transition.
func warp_to(location_id: String) -> void:
	if location_id not in discovered_warps:
		push_warning("WarpSystem: Cannot warp to undiscovered location '%s'." % location_id)
		return

	warp_initiated.emit(location_id)
	_play_warp_transition(location_id)


## Plays a fade-out / fade-in transition, then repositions the player.
func _play_warp_transition(location_id: String) -> void:
	_ensure_overlay()

	var tween := create_tween()
	# Fade out
	tween.tween_property(_transition_overlay, "color:a", 1.0, 0.3)
	# Wait briefly at black
	tween.tween_interval(0.2)
	# Callback to reposition player
	tween.tween_callback(_apply_warp.bind(location_id))
	# Fade in
	tween.tween_property(_transition_overlay, "color:a", 0.0, 0.3)


## Applies the warp destination — repositions the player on the overworld.
func _apply_warp(location_id: String) -> void:
	var data: Dictionary = _warp_data.get(location_id, {})
	if data.is_empty():
		return

	# Find the player and reposition
	var tree := get_tree()
	if not tree:
		return
	var players := tree.get_nodes_in_group("player")
	if players.is_empty():
		return
	var player: Node2D = players[0] as Node2D
	if player and data.has("position"):
		player.global_position = data["position"]


## Creates the fade overlay CanvasLayer if it doesn't exist yet.
func _ensure_overlay() -> void:
	if _transition_overlay and is_instance_valid(_transition_overlay):
		return

	var canvas_layer := CanvasLayer.new()
	canvas_layer.layer = 100
	add_child(canvas_layer)

	_transition_overlay = ColorRect.new()
	_transition_overlay.color = Color(0, 0, 0, 0)
	_transition_overlay.anchors_preset = Control.PRESET_FULL_RECT
	_transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas_layer.add_child(_transition_overlay)
