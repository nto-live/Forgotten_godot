# scripts/npc/city_center/the_mourning_baker.gd
# The Mourning Baker — Informant in the Graveyard District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_mourning_baker"
	npc_name = "The Mourning Baker"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
