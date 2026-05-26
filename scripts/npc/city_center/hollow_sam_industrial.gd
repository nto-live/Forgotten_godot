# scripts/npc/city_center/hollow_sam_industrial.gd
# Hollow Sam — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "hollow_sam_industrial"
	npc_name = "Hollow Sam"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
