# scripts/regions/broken_ski_slope/screen_0_2_slope_base.gd
# Slope Base — Mountain Road leg endpoint (arrival from City Center).
# Contains entrance_east anchor for the Mountain Road leg.
extends Node2D

const LEG_ID := "mountain_road"

@onready var entrance_east: Marker2D = $EntranceEast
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
		var success: bool = leg_mgr.enter_leg(LEG_ID, "east")
		if not success:
			_show_locked_message()


func _show_locked_message() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("mountain_road_locked")
