# scripts/npc/city_center/mildew_kate.gd
# Mildew Kate — Ambient NPC in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "mildew_kate"
	npc_name = "Mildew Kate"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
