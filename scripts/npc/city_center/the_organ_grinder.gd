# scripts/npc/city_center/the_organ_grinder.gd
# The Organ Grinder — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_organ_grinder"
	npc_name = "The Organ Grinder"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
