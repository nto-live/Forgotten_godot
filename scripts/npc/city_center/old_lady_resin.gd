# scripts/npc/city_center/old_lady_resin.gd
# Old Lady Resin — Informant in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "old_lady_resin"
	npc_name = "Old Lady Resin"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
