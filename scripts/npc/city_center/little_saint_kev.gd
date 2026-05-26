# scripts/npc/city_center/little_saint_kev.gd
# Little Saint Kev — Screaming Psalm sonic AOE ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "little_saint_kev"
	npc_name = "Little Saint Kev"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
