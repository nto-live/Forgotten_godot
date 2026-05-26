# scripts/npc/city_center/candlemouth_joan.gd
# Candlemouth Joan — Informant in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "candlemouth_joan"
	npc_name = "Candlemouth Joan"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
