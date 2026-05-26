# scripts/npc/city_center/deputy_mire.gd
# Deputy Mire — Marshal's deputy, informant in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "deputy_mire"
	npc_name = "Deputy Mire"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
