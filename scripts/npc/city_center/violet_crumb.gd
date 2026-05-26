# scripts/npc/city_center/violet_crumb.gd
# Violet Crumb — baker's daughter, informant in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "violet_crumb"
	npc_name = "Violet Crumb"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
