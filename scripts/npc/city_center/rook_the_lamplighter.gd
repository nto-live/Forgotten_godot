# scripts/npc/city_center/rook_the_lamplighter.gd
# Rook the Lamplighter — Informant in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "rook_the_lamplighter"
	npc_name = "Rook the Lamplighter"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
