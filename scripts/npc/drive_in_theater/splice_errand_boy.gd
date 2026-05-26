# scripts/npc/drive_in_theater/splice_errand_boy.gd
# Splice the Errand Boy — Recruit candidate after first Projection Booth visit.
# Located at screen (0,0) Projection Booth.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "splice_errand_boy"
	npc_name = "Splice the Errand Boy"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ally"]
	super._ready()
