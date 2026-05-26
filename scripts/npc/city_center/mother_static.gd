# scripts/npc/city_center/mother_static.gd
# Mother Static — Informant at the Radio Tower.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "mother_static"
	npc_name = "Mother Static"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
