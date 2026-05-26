# scripts/npc/city_center/miss_lattice.gd
# Miss Lattice — Informant in the School District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "miss_lattice"
	npc_name = "Miss Lattice"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Informant"]
	super._ready()
