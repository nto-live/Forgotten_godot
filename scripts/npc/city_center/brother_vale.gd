# scripts/npc/city_center/brother_vale.gd
# Brother Vale — Monk lore NPC in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "brother_vale"
	npc_name = "Brother Vale"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
