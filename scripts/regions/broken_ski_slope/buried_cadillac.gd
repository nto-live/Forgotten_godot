# scripts/regions/broken_ski_slope/buried_cadillac.gd
# Buried Cadillac — Interactive landmark on screen (2,2) Parking Lot.
# A snow-covered Cadillac partially buried in the parking lot.
# Interacting provides lore about the region's history.
extends Node2D

signal cadillac_examined

@onready var interaction_area: Area2D = $InteractionArea

var player_in_range: bool = false
var has_been_examined: bool = false


func _ready() -> void:
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact"):
		_examine_cadillac()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false


func _examine_cadillac() -> void:
	cadillac_examined.emit()
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("buried_cadillac")
	if not has_been_examined:
		has_been_examined = true
