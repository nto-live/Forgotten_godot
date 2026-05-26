# scripts/npc/city_center/miss_varnish.gd
# Miss Varnish — Informant in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "miss_varnish"
	npc_name = "Miss Varnish"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
