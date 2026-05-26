# scripts/npc/drive_in_theater/reel_eye_doreen.gd
# Reel-Eye Doreen — ShopkeeperNPC selling map items, ticket stubs only.
# Located at screen (0,1) Screen Tower.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "reel_eye_doreen"
	npc_name = "Reel-Eye Doreen"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper"]
	accepted_currency = "ticket_stubs"
	super._ready()
