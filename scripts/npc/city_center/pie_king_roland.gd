# scripts/npc/city_center/pie_king_roland.gd
# Pie King Roland — Ambient NPC in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "pie_king_roland"
	npc_name = "Pie King Roland"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
