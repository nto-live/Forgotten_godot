# scripts/npc/city_center/tarnished_lou.gd
# Tarnished Lou — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "tarnished_lou"
	npc_name = "Tarnished Lou"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
