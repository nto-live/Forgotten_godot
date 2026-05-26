# scripts/npc/city_center/the_ice_cream_coroner.gd
# The Ice Cream Coroner — Informant in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_ice_cream_coroner"
	npc_name = "The Ice Cream Coroner"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
