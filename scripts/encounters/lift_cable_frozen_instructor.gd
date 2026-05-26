# scripts/encounters/lift_cable_frozen_instructor.gd
# One-time encounter: Frozen Instructor at the midway station on the Lift Cable leg.
# A frozen ski instructor NPC who drops a one-time item upon dialogue resolution.
class_name LiftCableFrozenInstructor
extends Node2D

signal encounter_resolved

const ENCOUNTER_ID := "lift_cable_frozen_instructor"
const NPC_ID := "lift_cable_frozen_instructor"

## Item dropped on resolution.
@export var reward_item := "FrozenInstructorBadge"
@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _is_resolved := false
var _player_in_range := false


func _ready() -> void:
	# Check if already resolved via PlacementRegistry
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.is_resolved(NPC_ID):
		_is_resolved = true
		queue_free()
		return

	# Also check LegManager encounter state
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.is_encounter_cleared("lift_cable", ENCOUNTER_ID):
		_is_resolved = true
		queue_free()
		return

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer

	# Listen for dialogue end to resolve the encounter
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
		# Fallback: resolve immediately if no dialogue data exists
		_resolve()


func _on_dialogue_ended(ended_npc_id: String) -> void:
	if ended_npc_id == NPC_ID and not _is_resolved:
		_resolve()


func _resolve() -> void:
	_is_resolved = true

	# Give the reward item to the player
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats == null:
		player_stats = GameManager.player_stats
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item(reward_item)

	# Mark resolved in PlacementRegistry
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry:
		registry.mark_resolved(NPC_ID)

	# Mark encounter cleared in LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_encounter_cleared(ENCOUNTER_ID)

	encounter_resolved.emit()
	queue_free()
