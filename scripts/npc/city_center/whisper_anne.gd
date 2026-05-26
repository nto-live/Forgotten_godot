# scripts/npc/city_center/whisper_anne.gd
# Whisper Anne — Ambient NPC in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "whisper_anne"
	npc_name = "Whisper Anne"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
