# scripts/npc/city_center/the_static_twins.gd
# The Static Twins — Ambient NPCs at the Radio Tower.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_static_twins"
	npc_name = "The Static Twins"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
