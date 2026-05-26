# scripts/regions/drive_in_theater/screen_0_1_screen_tower.gd
# Screen Tower — Lift Cable leg endpoint with entrance_south anchor.
# Reel-Eye Doreen (shop) located here.
extends Node2D

const LEG_ID := "lift_cable"

@onready var entrance_south: Marker2D = $EntranceSouth
@onready var leg_trigger: Area2D = $LegTrigger


func _ready() -> void:
	if leg_trigger:
		leg_trigger.body_entered.connect(_on_leg_trigger_entered)


func _on_leg_trigger_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_attempt_leg_entry()


func _attempt_leg_entry() -> void:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.has_method("enter_leg"):
		var success: bool = leg_mgr.enter_leg(LEG_ID, "north")
		if not success:
			_show_locked_message()


func _show_locked_message() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("lift_cable_locked")
