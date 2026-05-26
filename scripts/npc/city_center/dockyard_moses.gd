# scripts/npc/city_center/dockyard_moses.gd
# Dockyard Moses — QuestGiver in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "dockyard_moses"
	npc_name = "Dockyard Moses"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
