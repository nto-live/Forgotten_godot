# scripts/npc/city_center/bell_choir_annie.gd
# Bell Choir Annie — Throwing knife support ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "bell_choir_annie"
	npc_name = "Bell Choir Annie"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
