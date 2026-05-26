# scripts/npc/city_center/old_bloom_pike.gd
# Old Bloom Pike — Shopkeeper in the Graveyard District.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "old_bloom_pike"
	npc_name = "Old Bloom Pike"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper"]
	accepted_currency = "coins"
	super._ready()
