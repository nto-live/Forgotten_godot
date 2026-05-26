# scripts/npc/city_center/moth_eaten_selene.gd
# Moth-Eaten Selene — Informant in the Residential District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "moth_eaten_selene"
	npc_name = "Moth-Eaten Selene"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
