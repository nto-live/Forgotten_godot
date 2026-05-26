# scripts/npc/city_center/father_mercyless.gd
# Father Mercyless — dark priest, quest giver in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "father_mercyless"
	npc_name = "Father Mercyless"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
