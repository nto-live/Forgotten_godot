# scripts/encounters/country_road_managers_daughter.gd
# One-time encounter: The Manager's Daughter on the Country Road leg.
# This is a CRITICAL encounter that gates The Manager Phase 2 in the Drive-In Theater.
# Resolving this encounter sets the `encounter_resolved_country_road_managers_daughter`
# flag, which allows the full Manager boss fight in the Concession Stand POI.
class_name CountryRoadManagersDaughter
extends Node2D

signal encounter_resolved

const ENCOUNTER_ID := "country_road_managers_daughter"
const NPC_ID := "country_road_managers_daughter"
const RESOLUTION_FLAG := "encounter_resolved_country_road_managers_daughter"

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
		# Fallback: resolve immediately with a message
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("The Manager's daughter tells you everything about her father's operation at the Drive-In. The Manager won't be able to hide anymore.")
		_resolve()


func _on_dialogue_ended(ended_npc_id: String) -> void:
	if ended_npc_id == NPC_ID and not _is_resolved:
		_resolve()


func _resolve() -> void:
	_is_resolved = true

	# Mark resolved in PlacementRegistry
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry:
		registry.mark_resolved(NPC_ID)

	# Mark encounter cleared in LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_encounter_cleared(ENCOUNTER_ID)

	# Set the critical flag that gates The Manager Phase 2
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("mark_encounter_resolved_" + ENCOUNTER_ID)

	# Also set via GameManager for redundancy
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("set_flag"):
		game_mgr.set_flag(RESOLUTION_FLAG)

	encounter_resolved.emit()
	queue_free()
