# scripts/npc/drive_in_theater/mop_and_bucket_maggs.gd
# Mop-and-Bucket Maggs — ShopkeeperNPC inside Restroom Block POI.
# Accepts ticket stubs only.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "mop_and_bucket_maggs"
	npc_name = "Mop-and-Bucket Maggs"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Shopkeeper"]
	accepted_currency = "ticket_stubs"
	super._ready()
