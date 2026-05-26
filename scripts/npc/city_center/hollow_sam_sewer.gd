# scripts/npc/city_center/hollow_sam_sewer.gd
# Hollow Sam (Sewer) — Informant in the Sewer.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "hollow_sam_sewer"
	npc_name = "Hollow Sam"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
