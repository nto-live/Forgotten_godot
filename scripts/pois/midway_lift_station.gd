# scripts/pois/midway_lift_station.gd
# Midway Lift Station POI for the Lift Cable leg.
# The world's only mid-leg save point. Contains a Marker2D with is_save_point
# metadata that SaveManager checks before allowing a save inside a leg.
class_name MidwayLiftStation
extends Node2D

signal save_point_activated

const POI_ID := "midway_lift_station"

@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var save_point_marker: Marker2D = $SavePointMarker
@onready var sprite: Sprite2D = $Sprite2D

var _player_in_range := false


func _ready() -> void:
	# Mark the save point marker with metadata so SaveManager can detect it
	if save_point_marker:
		save_point_marker.set_meta("is_save_point", true)

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _process(_delta: float) -> void:
	if not _player_in_range:
		return
	if Input.is_action_just_pressed("interact"):
		_interact()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = false


func _interact() -> void:
	# Attempt to save the game at this save point
	var save_mgr = get_node_or_null("/root/SaveManager")
	if save_mgr and save_mgr.has_method("save_game"):
		save_mgr.save_game()

	# Show confirmation message
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Progress saved at the midway station.")

	save_point_activated.emit()
