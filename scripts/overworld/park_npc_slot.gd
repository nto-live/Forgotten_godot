class_name ParkNPCSlot
extends Node2D
## Marker node placed in the Park scene to designate where a rescued NPC should appear.
## Each slot is assigned to a specific NPC ID and optionally defines a patrol/wander area.

## Which rescued NPC occupies this slot.
@export var npc_id: String = ""

## Optional wander bounds for the NPC (relative to slot position).
## If zero-area, the NPC stays at the slot position.
@export var patrol_area: Rect2 = Rect2(0, 0, 0, 0)


func _ready() -> void:
	add_to_group("park_npc_slot")
