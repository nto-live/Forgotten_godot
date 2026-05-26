# scripts/core/leg_descriptor.gd
# LegDescriptor — data record for a single traversal leg connecting two regions.
# Used by LegManager to resolve leg_id → scene, endpoints, and unlock conditions.
class_name LegDescriptor
extends Resource

## Unique identifier for this leg (e.g. "mountain_road", "country_road", "lift_cable").
@export var leg_id: String = ""

## Path to the leg's side-scrolling scene.
@export var scene_path: String = ""

## Two endpoint dictionaries: [{name, region, anchor}, {name, region, anchor}].
## Each endpoint defines a connection point between this leg and a region.
@export var endpoints: Array[Dictionary] = []

## The region_id of the source (starting) region.
@export var source_region: String = ""

## The region_id of the destination region.
@export var dest_region: String = ""

## Unlock condition expression evaluated by DialogueManager.evaluate_condition().
## Empty string means always unlocked.
@export var unlock_condition: String = ""
