# scripts/npc/city_center/nettle_finn.gd
# Nettle Finn — Street urchin ambient NPC in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "nettle_finn"
	npc_name = "Nettle Finn"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
