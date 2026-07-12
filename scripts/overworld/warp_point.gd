# scripts/overworld/warp_point.gd
# WarpPoint — an Area2D placed on overworld screens that registers with
# WarpSystem when the player steps on it. Shows a visual indicator for
# active (glowing) vs undiscovered (dim/hidden) state.
extends Area2D

## Unique identifier for this warp location.
@export var location_id: String = ""

## Human-readable name shown in the warp UI.
@export var display_name: String = ""

## Which region this warp point belongs to.
@export var region: String = ""

## Whether this warp point has been discovered by the player.
var is_discovered: bool = false

## Visual indicator sprite (child node named "Sprite" or "Indicator").
@onready var _indicator: Node2D = _find_indicator()


func _ready() -> void:
	# Connect area signals for player detection.
	body_entered.connect(_on_body_entered)

	# Check if already discovered (e.g. after loading a save).
	var warp_system = get_node_or_null("/root/WarpSystem")
	if warp_system:
		var warps: Array = warp_system.get_available_warps()
		if location_id in warps:
			is_discovered = true

	_update_visual()


## Called when a physics body enters this area.
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if is_discovered:
		return

	# First contact — register with WarpSystem.
	is_discovered = true
	var warp_system = get_node_or_null("/root/WarpSystem")
	if warp_system:
		warp_system.discover_warp(location_id, display_name, region, global_position)

	_update_visual()


## Updates the visual indicator based on discovery state.
func _update_visual() -> void:
	if _indicator == null:
		return

	if is_discovered:
		# Active / glowing state
		_indicator.modulate = Color(1.0, 1.0, 1.0, 1.0)
		_indicator.visible = true
	else:
		# Undiscovered / dim state
		_indicator.modulate = Color(0.4, 0.4, 0.4, 0.3)
		_indicator.visible = false


## Finds the visual indicator child node.
func _find_indicator() -> Node2D:
	if has_node("Indicator"):
		return get_node("Indicator") as Node2D
	if has_node("Sprite"):
		return get_node("Sprite") as Node2D
	if has_node("Sprite2D"):
		return get_node("Sprite2D") as Node2D
	return null
