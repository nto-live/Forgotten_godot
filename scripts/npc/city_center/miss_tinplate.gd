# scripts/npc/city_center/miss_tinplate.gd
# Miss Tinplate — Informant in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "miss_tinplate"
	npc_name = "Miss Tinplate"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
