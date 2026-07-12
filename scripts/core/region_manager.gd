# scripts/core/region_manager.gd
# OverworldRegionManager — owns the active region pointer and is the sole code
# path allowed to swap the overworld scene. Replaces the implicit "City is the
# world" assumption without changing existing behavior for region_id == "city_center".
# Registered as an autoload at /root/OverworldRegionManager.
extends Node

## Emitted after a region has been entered and the scene is ready.
signal region_entered(region_id: String, entry_anchor: String)

## Emitted when a new region is unlocked via connector completion.
signal region_unlocked(region_id: String)

## The currently active region identifier. Defaults to city_center for backward compat.
var current_region_id: String = "city_center"

## Regions the player has unlocked. Park is always available from the start.
var unlocked_regions: Array[String] = ["park"]

## The active RegionDescriptor for the current region.
var current_descriptor = null

## Authorization flag — only LegManager or SaveManager may trigger region switches.
## Set to true by authorize_transition() and consumed (reset to false) by enter_region().
var _transition_authorized: bool = false


func _ready() -> void:
	# Prime with the city_center descriptor so legacy scenes work without explicit entry.
	current_descriptor = get_descriptor("city_center")


## Authorize the next region transition. Called by LegManager or SaveManager before
## invoking enter_region(). Without this, enter_region() will reject the switch.
func authorize_transition() -> void:
	_transition_authorized = true


## Main entry point for activating a region. Resolves the descriptor, loads the
## overworld scene, and emits region_entered. Rejects unauthorized calls.
func enter_region(region_id: String, entry_anchor: String) -> void:
	if not _caller_is_authorized():
		push_error(
			"OverworldRegionManager: Unauthorized region switch to '%s'. "
			% region_id
			+ "Only LegManager or SaveManager may trigger region transitions."
		)
		return

	var descriptor = get_descriptor(region_id)
	if descriptor == null:
		push_error("OverworldRegionManager: No descriptor found for region_id '%s'." % region_id)
		return

	current_region_id = region_id
	current_descriptor = descriptor

	# Mirror state to GameManager for global access.
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "current_region_id" in game_mgr:
		game_mgr.current_region_id = region_id

	# Load the region's overworld scene.
	var scene_resource := load(descriptor.scene_path)
	if scene_resource == null:
		push_error(
			"OverworldRegionManager: Failed to load scene at '%s' for region '%s'."
			% [descriptor.scene_path, region_id]
		)
		return

	get_tree().change_scene_to_packed(scene_resource)

	# Store the entry anchor so the overworld scene can position the player.
	set_meta("entry_anchor", entry_anchor)

	region_entered.emit(region_id, entry_anchor)


## Resolve a region_id to its RegionDescriptor via the RegionRegistry autoload.
## Returns null if the region is not registered.
func get_descriptor(region_id: String):
	var registry = get_node_or_null("/root/RegionRegistry")
	if registry and registry.has_method("get_descriptor"):
		return registry.get_descriptor(region_id)

	# Fallback: construct a city_center descriptor if no registry is available.
	if region_id == "city_center":
		var fallback := RegionDescriptor.new()
		fallback.region_id = "city_center"
		fallback.width = 8
		fallback.height = 6
		fallback.theme_palette = "city_neutral"
		fallback.scene_path = "res://scenes/overworld.tscn"
		fallback.threat_level = "white"
		return fallback

	push_warning("OverworldRegionManager: RegionRegistry not found; cannot resolve '%s'." % region_id)
	return null


## Returns the grid width of the current region (for overworld_grid.gd consumption).
func get_grid_width() -> int:
	if current_descriptor:
		return current_descriptor.width
	return 8  # city_center fallback


## Returns the grid height of the current region (for overworld_grid.gd consumption).
func get_grid_height() -> int:
	if current_descriptor:
		return current_descriptor.height
	return 6  # city_center fallback


## Returns the theme palette of the current region.
func get_theme_palette() -> String:
	if current_descriptor:
		return current_descriptor.theme_palette
	return "city_neutral"


## Check and consume the authorization flag. Returns true if the transition was
## authorized by LegManager or SaveManager, false otherwise.
func _caller_is_authorized() -> bool:
	if _transition_authorized:
		_transition_authorized = false
		return true
	return false


# ---------------------------------------------------------------------------
# Region Unlock System
# ---------------------------------------------------------------------------

## Unlock a region by id. Park is always unlocked. Wastelands and City require
## connector level completion before they become accessible.
func unlock_region(region_id: String) -> void:
	if region_id in unlocked_regions:
		return
	unlocked_regions.append(region_id)
	region_unlocked.emit(region_id)


## Returns true if the given region has been unlocked by the player.
func is_region_unlocked(region_id: String) -> bool:
	# Park is always unlocked regardless of state.
	if region_id == "park":
		return true
	return region_id in unlocked_regions
