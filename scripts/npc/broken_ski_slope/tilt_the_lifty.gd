# scripts/npc/broken_ski_slope/tilt_the_lifty.gd
# Tilt the Lifty — ShopkeeperNPC selling chairlift tickets and snow gear.
# Located at screen (0,2) Slope Base.
extends "res://scripts/npc/shopkeeper_npc.gd"

func _ready() -> void:
	npc_id = "tilt_the_lifty"
	npc_name = "Tilt the Lifty"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Shopkeeper"]
	accepted_currency = "coins"
	super._ready()
