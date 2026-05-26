# scripts/npc/drive_in_theater/old_smoke.gd
# Old Smoke — One-time trader encounter.
# Located at screen (2,0) Ticket Gatehouse.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "old_smoke"
	npc_name = "Old Smoke"
	presence_context = PresenceContext.ONE_TIME_ENCOUNTER
	roles = ["Trader"]
	super._ready()
