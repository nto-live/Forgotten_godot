# scripts/npc/city_center/brother_flint.gd
# Brother Flint — Lore NPC in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "brother_flint"
	npc_name = "Brother Flint"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
