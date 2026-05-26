# scripts/npc/city_center/sugar_finger_rae.gd
# Sugar-Finger Rae — Ambient NPC in the Graveyard District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "sugar_finger_rae"
	npc_name = "Sugar-Finger Rae"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
