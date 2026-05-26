# scripts/npc/city_center/tallow_pete.gd
# Tallow Pete — Ambient NPC in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "tallow_pete"
	npc_name = "Tallow Pete"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
