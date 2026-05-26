# scripts/npc/city_center/mister_quarry.gd
# Mister Quarry — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "mister_quarry"
	npc_name = "Mister Quarry"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
