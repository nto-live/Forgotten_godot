# scripts/npc/city_center/smokehouse_earl.gd
# Smokehouse Earl — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "smokehouse_earl"
	npc_name = "Smokehouse Earl"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
