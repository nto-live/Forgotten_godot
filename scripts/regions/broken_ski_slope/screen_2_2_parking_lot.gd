# scripts/regions/broken_ski_slope/screen_2_2_parking_lot.gd
# Parking Lot — Wolfheart Anya encounter and buried Cadillac landmark.
extends Node2D

@onready var buried_cadillac: Node2D = $BuriedCadillac
@onready var anya_trigger: Area2D = $AnyaTrigger

var anya_encounter_resolved: bool = false


func _ready() -> void:
	_check_encounter_state()
	if anya_trigger:
		anya_trigger.body_entered.connect(_on_anya_trigger_entered)


func _check_encounter_state() -> void:
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("is_resolved"):
		anya_encounter_resolved = placement_reg.is_resolved("wolfheart_anya")
	if anya_encounter_resolved and anya_trigger:
		anya_trigger.queue_free()


func _on_anya_trigger_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not anya_encounter_resolved:
		_start_anya_encounter()


func _start_anya_encounter() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("wolfheart_anya")


func interact_with_cadillac() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("buried_cadillac")
