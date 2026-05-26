# scripts/npc/city_center/goldtooth_mara.gd
# Goldtooth Mara — Shopkeeper in the Docks District.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "goldtooth_mara"
	npc_name = "Goldtooth Mara"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper"]
	accepted_currency = "coins"
	super._ready()
