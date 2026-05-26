# scripts/npc/city_center/the_marble_kid.gd
# The Marble Kid — Ambient NPC in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_marble_kid"
	npc_name = "The Marble Kid"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
