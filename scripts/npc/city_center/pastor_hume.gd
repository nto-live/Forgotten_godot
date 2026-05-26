# scripts/npc/city_center/pastor_hume.gd
# Pastor Hume — town preacher, informant in Town Square.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "pastor_hume"
	npc_name = "Pastor Hume"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
