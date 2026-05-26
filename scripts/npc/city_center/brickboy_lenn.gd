# scripts/npc/city_center/brickboy_lenn.gd
# Brickboy Lenn — junior enforcer ally in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "brickboy_lenn"
	npc_name = "Brickboy Lenn"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
