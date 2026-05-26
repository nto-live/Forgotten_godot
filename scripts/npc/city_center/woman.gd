# scripts/npc/city_center/woman.gd
# Woman — Ambient NPC in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "woman"
	npc_name = "Woman"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
