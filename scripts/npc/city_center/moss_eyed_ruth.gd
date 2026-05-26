# scripts/npc/city_center/moss_eyed_ruth.gd
# Moss-Eyed Ruth — Informant in the Sewer.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "moss_eyed_ruth"
	npc_name = "Moss-Eyed Ruth"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
