# scripts/npc/city_center/marshal_gentry.gd
# Marshal Gentry — quest hub NPC in Town Square.
# His "lost and found" quest unlocks the Country Road leg to Drive-In Theater.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "marshal_gentry"
	npc_name = "Marshal Gentry"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver", "Informant"]
	super._ready()
