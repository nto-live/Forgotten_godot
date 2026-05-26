# scripts/npc/city_center/crowbar_ellis.gd
# Crowbar Ellis — Ambient NPC in the Sewer.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "crowbar_ellis"
	npc_name = "Crowbar Ellis"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
