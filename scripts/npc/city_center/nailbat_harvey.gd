# scripts/npc/city_center/nailbat_harvey.gd
# Nailbat Harvey — Ally in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "nailbat_harvey"
	npc_name = "Nailbat Harvey"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
