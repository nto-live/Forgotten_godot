# scripts/npc/broken_ski_slope/wolfheart_anya.gd
# Wolfheart Anya — OneTimeEncounter at Parking Lot (2,2).
# Recruit candidate: joins as ally if Charlie shares a consumable.
extends "res://scripts/npc/npc_base.gd"

signal anya_recruited
signal anya_departed

var has_been_recruited: bool = false


func _ready() -> void:
	npc_id = "wolfheart_anya"
	npc_name = "Wolfheart Anya"
	presence_context = PresenceContext.ONE_TIME_ENCOUNTER
	roles = ["Ally"]
	super._ready()


func _fallback_interaction() -> void:
	# Anya's encounter dialogue is handled by DialogueManager
	pass


func recruit() -> void:
	has_been_recruited = true
	anya_recruited.emit()
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved(npc_id)


func depart() -> void:
	anya_departed.emit()
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved(npc_id)
	queue_free()
