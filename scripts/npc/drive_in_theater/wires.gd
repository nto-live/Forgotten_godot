# scripts/npc/drive_in_theater/wires.gd
# Wires — Quest Giver NPC, drops Lift Cable projector motor.
# Located at screen (1,0) Lot Perimeter.
extends "res://scripts/npc/npc_base.gd"

func _ready() -> void:
	npc_id = "wires"
	npc_name = "Wires"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	super._ready()
