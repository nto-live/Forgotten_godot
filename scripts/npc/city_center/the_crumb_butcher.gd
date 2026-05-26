# scripts/npc/city_center/the_crumb_butcher.gd
# The Crumb Butcher — Shopkeeper in the Docks District.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "the_crumb_butcher"
	npc_name = "The Crumb Butcher"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper"]
	accepted_currency = "coins"
	super._ready()
