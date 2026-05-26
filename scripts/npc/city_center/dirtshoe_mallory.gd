# scripts/npc/city_center/dirtshoe_mallory.gd
# Dirtshoe Mallory — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "dirtshoe_mallory"
	npc_name = "Dirtshoe Mallory"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
