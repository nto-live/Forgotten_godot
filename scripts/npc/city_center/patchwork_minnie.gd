# scripts/npc/city_center/patchwork_minnie.gd
# Patchwork Minnie — Ambient NPC in the Graveyard District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "patchwork_minnie"
	npc_name = "Patchwork Minnie"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
