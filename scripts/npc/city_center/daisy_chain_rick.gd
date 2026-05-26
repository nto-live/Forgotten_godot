# scripts/npc/city_center/daisy_chain_rick.gd
# Daisy Chain Rick — Ambient NPC in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "daisy_chain_rick"
	npc_name = "Daisy Chain Rick"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
