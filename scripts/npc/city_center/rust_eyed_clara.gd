# scripts/npc/city_center/rust_eyed_clara.gd
# Rust-Eyed Clara — Ambient NPC in the Industrial District.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "rust_eyed_clara"
	npc_name = "Rust-Eyed Clara"
	presence_context = PresenceContext.OVERWORLD
	roles = ["Ambient"]
	super._ready()
