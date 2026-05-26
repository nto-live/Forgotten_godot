# scripts/npc/city_center/choirboy_vincent.gd
# Choirboy Vincent — Ally in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "choirboy_vincent"
	npc_name = "Choirboy Vincent"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
