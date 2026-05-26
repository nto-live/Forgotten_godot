# scripts/npc/city_center/the_funeral_baker.gd
# The Funeral Baker — Informant in the Graveyard District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_funeral_baker"
	npc_name = "The Funeral Baker"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
