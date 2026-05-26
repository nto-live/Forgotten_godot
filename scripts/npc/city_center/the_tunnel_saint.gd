# scripts/npc/city_center/the_tunnel_saint.gd
# The Tunnel Saint — QuestGiver in the Graveyard District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_tunnel_saint"
	npc_name = "The Tunnel Saint"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
