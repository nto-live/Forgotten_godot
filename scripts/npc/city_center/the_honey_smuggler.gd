# scripts/npc/city_center/the_honey_smuggler.gd
# The Honey Smuggler — Informant in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_honey_smuggler"
	npc_name = "The Honey Smuggler"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
