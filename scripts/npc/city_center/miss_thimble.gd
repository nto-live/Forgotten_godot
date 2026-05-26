# scripts/npc/city_center/miss_thimble.gd
# Miss Thimble — Seamstress lore NPC in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "miss_thimble"
	npc_name = "Miss Thimble"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
