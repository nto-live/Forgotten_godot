# scripts/npc/city_center/sable_june.gd
# Sable June — Ambient NPC in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "sable_june"
	npc_name = "Sable June"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
