# scripts/npc/city_center/the_fry_oil_prophet.gd
# The Fry Oil Prophet — Informant in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_fry_oil_prophet"
	npc_name = "The Fry Oil Prophet"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
