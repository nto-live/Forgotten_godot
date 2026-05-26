# scripts/npc/drive_in_theater/stub_hand_riley.gd
# Stub-Hand Riley — Gatekeeper + ShopkeeperNPC, ticket stubs only.
# Located at screen (0,2) Burnt Cadillac Row.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "stub_hand_riley"
	npc_name = "Stub-Hand Riley"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper", "Gatekeeper"]
	accepted_currency = "ticket_stubs"
	super._ready()
