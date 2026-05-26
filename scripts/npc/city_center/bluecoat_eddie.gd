# scripts/npc/city_center/bluecoat_eddie.gd
# Bluecoat Eddie — patrol officer, informant in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "bluecoat_eddie"
	npc_name = "Bluecoat Eddie"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
