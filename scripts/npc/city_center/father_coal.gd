# scripts/npc/city_center/father_coal.gd
# Father Coal — Long-range sniper overwatch ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "father_coal"
	npc_name = "Father Coal"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
