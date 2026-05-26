# scripts/npc/city_center/the_tunnel_saint_sewer.gd
# The Tunnel Saint (Sewer) — QuestGiver in the Sewer.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_tunnel_saint_sewer"
	npc_name = "The Tunnel Saint"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
