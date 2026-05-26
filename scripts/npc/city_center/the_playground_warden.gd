# scripts/npc/city_center/the_playground_warden.gd
# The Playground Warden — Ally in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_playground_warden"
	npc_name = "The Playground Warden"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
