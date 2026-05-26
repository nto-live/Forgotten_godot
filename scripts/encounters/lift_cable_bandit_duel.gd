# scripts/encounters/lift_cable_bandit_duel.gd
# One-time encounter: Bandit Duel mid-cable on the Lift Cable leg.
# A no-retreat combat zone — once the player enters, they cannot leave until
# the encounter is resolved (bandit defeated or player dies).
class_name LiftCableBanditDuel
extends Node2D

signal encounter_resolved

const ENCOUNTER_ID := "lift_cable_bandit_duel"
const NPC_ID := "lift_cable_bandit_duel"

## Number of bandits to spawn in the duel.
@export var bandit_count := 2
@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var retreat_blocker: StaticBody2D = $RetreatBlocker
@onready var sprite: Sprite2D = $Sprite2D

var _is_resolved := false
var _encounter_active := false
var _enemies_remaining := 0


func _ready() -> void:
	# Check if already resolved via PlacementRegistry
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.is_resolved(NPC_ID):
		_is_resolved = true
		_hide_encounter()
		return

	# Also check LegManager encounter state
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.is_encounter_cleared("lift_cable", ENCOUNTER_ID):
		_is_resolved = true
		_hide_encounter()
		return

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer

	# Hide the retreat blocker until the encounter starts
	if retreat_blocker:
		retreat_blocker.visible = false
		for child in retreat_blocker.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	if _is_resolved or _encounter_active:
		return
	_start_encounter()


func _start_encounter() -> void:
	_encounter_active = true

	# Activate the retreat blocker — no going back
	if retreat_blocker:
		retreat_blocker.visible = true
		for child in retreat_blocker.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", false)

	# Spawn bandit enemies
	_enemies_remaining = bandit_count
	for i in range(bandit_count):
		_spawn_bandit(i)

	# Disable the trigger so it doesn't re-fire
	if trigger_area:
		trigger_area.monitoring = false


func _spawn_bandit(index: int) -> void:
	# Create a basic bandit enemy node. In a full implementation this would
	# instantiate a bandit scene; here we create a placeholder that signals on death.
	var bandit := Node2D.new()
	bandit.name = "CableBandit_%d" % index
	bandit.position = Vector2(40.0 * (index + 1), 0)
	bandit.set_meta("is_encounter_enemy", true)
	add_child(bandit)

	# Connect to tree_exiting to track when bandits are defeated
	bandit.tree_exiting.connect(_on_bandit_defeated)


func _on_bandit_defeated() -> void:
	_enemies_remaining -= 1
	if _enemies_remaining <= 0 and _encounter_active:
		_resolve()


func _resolve() -> void:
	_is_resolved = true
	_encounter_active = false

	# Remove the retreat blocker
	if retreat_blocker:
		retreat_blocker.visible = false
		for child in retreat_blocker.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)

	# Mark resolved in PlacementRegistry
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry:
		registry.mark_resolved(NPC_ID)

	# Mark encounter cleared in LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_encounter_cleared(ENCOUNTER_ID)

	encounter_resolved.emit()


func _hide_encounter() -> void:
	# Hide all visual elements when already resolved
	if sprite:
		sprite.visible = false
	if retreat_blocker:
		retreat_blocker.visible = false
