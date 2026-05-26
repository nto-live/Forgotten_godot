# scripts/npc/city_center/rivet_jack.gd
# Rivet Jack — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "rivet_jack"
	npc_name = "Rivet Jack"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
