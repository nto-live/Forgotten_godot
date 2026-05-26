# scripts/npc/city_center/the_broken_referee.gd
# The Broken Referee — former sports ref, ambient NPC in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_broken_referee"
	npc_name = "The Broken Referee"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
