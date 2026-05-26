# scripts/npc/city_center/rustwater_abe.gd
# Rustwater Abe — Ambient NPC in the Sewer.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "rustwater_abe"
	npc_name = "Rustwater Abe"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
