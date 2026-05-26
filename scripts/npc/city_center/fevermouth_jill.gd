# scripts/npc/city_center/fevermouth_jill.gd
# Fevermouth Jill — Informant in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "fevermouth_jill"
	npc_name = "Fevermouth Jill"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
