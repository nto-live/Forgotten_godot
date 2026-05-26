# scripts/npc/city_center/ragpicker_hollis.gd
# Ragpicker Hollis — Ambient NPC in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "ragpicker_hollis"
	npc_name = "Ragpicker Hollis"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
