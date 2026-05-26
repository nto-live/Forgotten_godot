# scripts/npc/city_center/the_choir_marshal.gd
# The Choir Marshal — Ally in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_choir_marshal"
	npc_name = "The Choir Marshal"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
