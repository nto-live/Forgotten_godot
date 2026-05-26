# scripts/npc/city_center/coach_ironwell.gd
# Coach Ironwell — Informant in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "coach_ironwell"
	npc_name = "Coach Ironwell"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
