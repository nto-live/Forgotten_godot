# scripts/npc/broken_ski_slope/lodge_keeper.gd
# Lodge Keeper — ShopkeeperNPC at the Lodge, guestbook quest giver.
# Located at screen (1,2). Sells consumables; gated post-Concierge.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "lodge_keeper"
	npc_name = "Lodge Keeper"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper", "QuestGiver"]
	accepted_currency = "coins"
	super._ready()
