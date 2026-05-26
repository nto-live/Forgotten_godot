# scripts/npc/city_center/sister_mercy_9.gd
# Sister Mercy-9 — Combat medic ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "sister_mercy_9"
	npc_name = "Sister Mercy-9"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
