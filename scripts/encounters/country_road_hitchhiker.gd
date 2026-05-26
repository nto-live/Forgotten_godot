# scripts/encounters/country_road_hitchhiker.gd
# One-time encounter: Hitchhiker on the Country Road leg.
# A dialogue-based encounter. The hitchhiker shares lore and can provide
# a small reward upon resolution.
class_name CountryRoadHitchhiker
extends Node2D

signal encounter_resolved

const ENCOUNTER_ID := "country_road_hitchhiker"
const NPC_ID := "country_road_hitchhiker"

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
	var started := DialogueManager.start_dialogue(NPC_ID)
	if not started:
		# Fallback: resolve immediately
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
