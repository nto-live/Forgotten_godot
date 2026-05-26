# scripts/npc/city_center/father_morrow.gd
# Father Morrow — ShopkeeperNPC inside St. Brassus cathedral.
# Sells holy items and provides quest hooks for the Cathedral District.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "father_morrow"
	npc_name = "Father Morrow"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Shopkeeper", "QuestGiver"]
	accepted_currency = "coins"
	super._ready()
