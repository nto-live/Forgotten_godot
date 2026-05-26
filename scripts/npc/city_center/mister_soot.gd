# scripts/npc/city_center/mister_soot.gd
# Mister Soot — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "mister_soot"
	npc_name = "Mister Soot"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
