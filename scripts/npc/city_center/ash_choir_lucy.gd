# scripts/npc/city_center/ash_choir_lucy.gd
# Ash Choir Lucy — Choir member informant in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "ash_choir_lucy"
	npc_name = "Ash Choir Lucy"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
