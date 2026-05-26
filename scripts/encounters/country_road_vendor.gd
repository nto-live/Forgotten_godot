# scripts/encounters/country_road_vendor.gd
# One-time encounter: Vendor on the Country Road leg.
# A one-time trader who sells limited supplies and disappears after the encounter.
class_name CountryRoadVendor
extends Node2D

signal encounter_resolved

const ENCOUNTER_ID := "country_road_vendor"
const NPC_ID := "country_road_vendor"

@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _is_resolved := false
var _player_in_range := false


func _ready() -> void:
	# Check if already resolved
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.is_resolved(NPC_ID):
		_is_resolved = true
		queue_free()
		return

	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.is_encounter_cleared("country_road", ENCOUNTER_ID):
		_is_resolved = true
		queue_free()
		return

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer

	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _process(_delta: float) -> void:
	if _is_resolved or not _player_in_range:
		return
	if Input.is_action_just_pressed("interact"):
		_start_encounter()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = false


func _start_encounter() -> void:
	# Start dialogue/shop through DialogueManager
	var started := DialogueManager.start_dialogue(NPC_ID)
	if not started:
		# Fallback: open a simple shop UI
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("open_shop"):
			dialogue_ui.open_shop(NPC_ID, "Road Vendor", _get_stock())
		else:
			_resolve()


func _on_dialogue_ended(ended_npc_id: String) -> void:
	if ended_npc_id == NPC_ID and not _is_resolved:
		_resolve()


func _resolve() -> void:
	_is_resolved = true

	# Mark resolved
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry:
		registry.mark_resolved(NPC_ID)

	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_encounter_cleared(ENCOUNTER_ID)

	encounter_resolved.emit()
	queue_free()


func _get_stock() -> Array:
	return [
		{"item_id": "health_potion", "price": 20, "quantity": 3},
		{"item_id": "smoke_bomb", "price": 30, "quantity": 2},
		{"item_id": "road_flare", "price": 15, "quantity": 4},
		{"item_id": "energy_bar", "price": 10, "quantity": 5},
	]
