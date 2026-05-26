# scripts/npc/city_center/the_tin_deacon.gd
# The Tin Deacon — Informant in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_tin_deacon"
	npc_name = "The Tin Deacon"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
