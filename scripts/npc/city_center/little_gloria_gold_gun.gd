# scripts/npc/city_center/little_gloria_gold_gun.gd
# Little Gloria with the Gold Gun — Ally at the Radio Tower.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "little_gloria_gold_gun"
	npc_name = "Little Gloria with the Gold Gun"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
