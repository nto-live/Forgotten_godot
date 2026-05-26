# scripts/npc/city_center/biscuit_jane.gd
# Biscuit Jane — Ambient NPC in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "biscuit_jane"
	npc_name = "Biscuit Jane"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
