# scripts/npc/city_center/choirboy_cain.gd
# Choirboy Cain — Informant at the Radio Tower.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "choirboy_cain"
	npc_name = "Choirboy Cain"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
