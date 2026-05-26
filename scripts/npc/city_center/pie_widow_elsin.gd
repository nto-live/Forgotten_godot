# scripts/npc/city_center/pie_widow_elsin.gd
# Pie Widow Elsin — Status-effect pies support ally in the Cathedral District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "pie_widow_elsin"
	npc_name = "Pie Widow Elsin"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally", "Informant"]
	super._ready()
