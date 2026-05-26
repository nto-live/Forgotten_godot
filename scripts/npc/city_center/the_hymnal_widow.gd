# scripts/npc/city_center/the_hymnal_widow.gd
# The Hymnal Widow — Mourning widow informant in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_hymnal_widow"
	npc_name = "The Hymnal Widow"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
