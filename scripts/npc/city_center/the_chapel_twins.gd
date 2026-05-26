# scripts/npc/city_center/the_chapel_twins.gd
# The Chapel Twins — Synchronized crossfire pair ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_chapel_twins"
	npc_name = "The Chapel Twins"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
