# scripts/npc/city_center/the_cradle_rat.gd
# The Cradle Rat — Ambient child NPC in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_cradle_rat"
	npc_name = "The Cradle Rat"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
