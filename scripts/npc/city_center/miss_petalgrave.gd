# scripts/npc/city_center/miss_petalgrave.gd
# Miss Petalgrave — Informant in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "miss_petalgrave"
	npc_name = "Miss Petalgrave"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
