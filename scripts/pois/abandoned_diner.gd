# scripts/pois/abandoned_diner.gd
# Abandoned Diner POI for the Country Road leg.
# A one-time-stocking shopkeeper (Diner Marge) who sells limited supplies.
# Once her stock is purchased, she remains but has nothing left to sell.
class_name AbandonedDiner
extends Node2D

signal shop_opened
signal stock_depleted

const POI_ID := "abandoned_diner"
const NPC_ID := "diner_marge"

@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _player_in_range := false
var _stock_empty := false


func _ready() -> void:
	# Check if stock was already depleted (persisted via PlacementRegistry)
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("is_resolved"):
		_stock_empty = registry.is_resolved(POI_ID + "_stock")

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
	if _stock_empty:
		# Diner Marge has nothing left
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("Marge wipes the counter. 'All out, sugar. Come back next lifetime.'")
		return

	# Open shop dialogue
	var started := DialogueManager.start_dialogue(NPC_ID)
	if not started:
		# Fallback: open shop UI directly
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("open_shop"):
			dialogue_ui.open_shop(NPC_ID, "Diner Marge", _get_stock())

	shop_opened.emit()

	# Listen for shop close to check if stock is depleted
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended, CONNECT_ONE_SHOT)


func _on_dialogue_ended(_ended_npc_id: String) -> void:
	# After shop interaction, check if stock should be marked depleted
	# For simplicity, mark as depleted after first full interaction
	_stock_empty = true
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("mark_resolved"):
		registry.mark_resolved(POI_ID + "_stock")
	stock_depleted.emit()


func _get_stock() -> Array:
	return [
		{"item_id": "road_ration", "price": 15, "quantity": 5},
		{"item_id": "coffee_thermos", "price": 25, "quantity": 2},
		{"item_id": "bandage_roll", "price": 10, "quantity": 4},
		{"item_id": "crow_repellent", "price": 35, "quantity": 1},
	]
