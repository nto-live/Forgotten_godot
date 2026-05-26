# scripts/npc/city_center/benny_the_bellringer.gd
# Benny the Bellringer — Perfect-accuracy revolver ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "benny_the_bellringer"
	npc_name = "Benny the Bellringer"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
