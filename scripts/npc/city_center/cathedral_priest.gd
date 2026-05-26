# scripts/npc/city_center/cathedral_priest.gd
# Cathedral Priest — NPC in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "cathedral_priest"
	npc_name = "Cathedral Priest"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
