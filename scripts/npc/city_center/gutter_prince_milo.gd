# scripts/npc/city_center/gutter_prince_milo.gd
# Gutter Prince Milo — Informant in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "gutter_prince_milo"
	npc_name = "Gutter Prince Milo"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
