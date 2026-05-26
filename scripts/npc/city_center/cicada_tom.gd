# scripts/npc/city_center/cicada_tom.gd
# Cicada Tom — Ambient NPC in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "cicada_tom"
	npc_name = "Cicada Tom"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
