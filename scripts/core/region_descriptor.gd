# scripts/core/region_descriptor.gd
# RegionDescriptor — data record for a single overworld region.
# Used by OverworldRegionManager to resolve region_id → scene, grid size, and palette.
class_name RegionDescriptor
extends Resource

## Unique identifier for this region (e.g. "city_center", "broken_ski_slope").
@export var region_id: String = ""

## Grid width in screens.
@export var width: int = 8

## Grid height in screens.
@export var height: int = 6

## Theme palette identifier used by the overworld renderer.
@export var theme_palette: String = "city_neutral"

## Path to the overworld scene for this region.
@export var scene_path: String = "res://scenes/overworld.tscn"

## Current threat level state: "white", "yellow", or "red".
@export var threat_level: String = "white"
