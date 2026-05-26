# scripts/npc/city_center/switchblade_theo.gd
# Switchblade Theo — Ambient NPC in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "switchblade_theo"
	npc_name = "Switchblade Theo"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
