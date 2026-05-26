# scripts/npc/city_center/the_breadline_baron.gd
# The Breadline Baron — QuestGiver in the Docks District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "the_breadline_baron"
	npc_name = "The Breadline Baron"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
