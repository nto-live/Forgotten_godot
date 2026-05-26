# scripts/regions/broken_ski_slope/screen_2_0_summit_lifthouse.gd
# Summit Lifthouse — Lift Cable leg endpoint (departs to Drive-In Theater).
# Contains entrance_north anchor for the Lift Cable leg.
extends Node2D

const LEG_ID := "lift_cable"

@onready var entrance_north: Marker2D = $EntranceNorth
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
		var success: bool = leg_mgr.enter_leg(LEG_ID, "south")
		if not success:
			_show_locked_message()


func _show_locked_message() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("lift_cable_locked")
