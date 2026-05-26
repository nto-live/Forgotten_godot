# scripts/npc/city_center/mayor_candlewick.gd
# Mayor Candlewick — town mayor, quest giver in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "mayor_candlewick"
	npc_name = "Mayor Candlewick"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
