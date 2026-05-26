# scripts/pois/overlook_turnout.gd
# Overlook Turnout POI for the Mountain Road leg.
# Decorative vista with lore interaction — the player can interact to read
# a plaque or observe the view, triggering a lore dialogue.
class_name OverlookTurnout
extends Node2D

signal lore_viewed

const POI_ID := "overlook_turnout"
const LORE_NPC_ID := "overlook_turnout_plaque"

@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _player_in_range := false
var _has_viewed := false


func _ready() -> void:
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
	# Try to start lore dialogue through DialogueManager
	var started := DialogueManager.start_dialogue(LORE_NPC_ID)
	if not started:
		# Fallback: show a simple lore message
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("A breathtaking view of the valley below. The mountain road stretches endlessly into the snow-covered peaks.")
	if not _has_viewed:
		_has_viewed = true
		lore_viewed.emit()
