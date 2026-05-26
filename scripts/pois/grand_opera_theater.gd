# scripts/pois/grand_opera_theater.gd
# Grand Opera Theater POI — Cathedral-style interior in City Center (Screen 6,3).
# Multi-floor side-scrolling level with a hidden basement containing Maestro Velluto.
# The player can either befriend Velluto for the Resonant Crescendo ability,
# or kill him for the "Standing Ovation" achievement and Velluto's Baton weapon.
class_name GrandOperaTheater
extends Node2D

signal theater_cleared
signal maestro_befriended
signal maestro_killed
signal achievement_unlocked(achievement_id: String)

const POI_ID := "grand_opera_theater"
const MAESTRO_NPC_ID := "maestro_velluto"
const USHER_NPC_ID := "usher_graves"
const ACHIEVEMENT_ID := "standing_ovation"
const ABILITY_ID := "resonant_crescendo"

@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D
@onready var basement_trapdoor: Area2D = $BasementTrapdoor

var _player_in_range := false
var _combat_cleared := false
var _basement_unlocked := false
var _maestro_alive := true
var _maestro_interacted := false
var _ability_granted := false


func _ready() -> void:
	# Check persisted state
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("is_resolved"):
		if registry.is_resolved(MAESTRO_NPC_ID + "_killed"):
			_maestro_alive = false
			_maestro_interacted = true
		elif registry.is_resolved(MAESTRO_NPC_ID + "_befriended"):
			_maestro_interacted = true
			_ability_granted = true

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer

	# Basement trapdoor starts locked
	if basement_trapdoor:
		basement_trapdoor.monitoring = false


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
	if not _combat_cleared:
		_start_combat_encounter()
		return

	if not _basement_unlocked:
		_unlock_basement()
		return

	# If in basement area, interact with Maestro
	if _maestro_alive and not _maestro_interacted:
		_interact_with_maestro()
	elif not _maestro_alive:
		_show_empty_basement()
	else:
		_maestro_lore_dialogue()


# ---------------------------------------------------------------------------
# Combat Encounter (Floor 2 — Stage & Wings)
# ---------------------------------------------------------------------------

func _start_combat_encounter() -> void:
	# Trigger wave-based combat on Floor 2
	# This would normally load the side-scroller combat scene
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Squatters emerge from the wings. The stage is set for a fight.")

	# In full implementation, this triggers the wave spawner.
	# For now, mark as cleared after interaction (placeholder).
	_combat_cleared = true
	_unlock_basement()


func _unlock_basement() -> void:
	_basement_unlocked = true
	if basement_trapdoor:
		basement_trapdoor.monitoring = true

	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("A trapdoor creaks open on the stage. Stairs descend into darkness.")


# ---------------------------------------------------------------------------
# Maestro Velluto Interaction (Basement)
# ---------------------------------------------------------------------------

func _interact_with_maestro() -> void:
	# Peaceful interaction — start dialogue
	var started := DialogueManager.start_dialogue(MAESTRO_NPC_ID)
	if not started:
		_fallback_maestro_dialogue()

	# Listen for dialogue end to grant ability
	DialogueManager.dialogue_ended.connect(_on_maestro_dialogue_ended, CONNECT_ONE_SHOT)


func _on_maestro_dialogue_ended(_ended_npc_id: String) -> void:
	if _maestro_interacted:
		return
	_grant_ability()


func _grant_ability() -> void:
	_maestro_interacted = true
	_ability_granted = true

	# Persist the befriend state
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("mark_resolved"):
		registry.mark_resolved(MAESTRO_NPC_ID + "_befriended")

	# Grant the Resonant Crescendo ability to the player
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.player_stats:
		if not game_mgr.player_stats.inventory.has(ABILITY_ID):
			game_mgr.player_stats.inventory.append(ABILITY_ID)

	# Show ability celebration
	var celebration = get_node_or_null("/root/AbilityCelebration")
	if celebration and celebration.has_method("show_ability"):
		celebration.show_ability("Resonant Crescendo", "Hold Operatic Scream to charge a devastating cone attack.")

	maestro_befriended.emit()


func _fallback_maestro_dialogue() -> void:
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("The Maestro opens his eyes. 'You... you hear it too? The music?' He offers to teach you a lost vocal technique.")
	_grant_ability()


func _maestro_lore_dialogue() -> void:
	var started := DialogueManager.start_dialogue(MAESTRO_NPC_ID + "_lore")
	if not started:
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("The Maestro conducts the silence. 'Every note matters, my boy. Every single one.'")


func _show_empty_basement() -> void:
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("The conductor's podium stands empty. Sheet music drifts in a draft that shouldn't exist.")


# ---------------------------------------------------------------------------
# Kill Path — Called when player attacks Maestro Velluto
# ---------------------------------------------------------------------------

## Called by the combat system when the player damages Maestro Velluto.
## Maestro has 1 HP and does not fight back.
func on_maestro_killed() -> void:
	if not _maestro_alive:
		return

	_maestro_alive = false
	_maestro_interacted = true

	# Show death dialogue
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Maestro Velluto crumples. '...the music... stops...'")

	# Persist the kill state
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("mark_resolved"):
		registry.mark_resolved(MAESTRO_NPC_ID + "_killed")

	# Drop Velluto's Baton weapon
	_drop_baton()

	# Unlock achievement
	_unlock_achievement()

	maestro_killed.emit()


func _drop_baton() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.player_stats:
		if not game_mgr.player_stats.inventory.has("velluto_baton"):
			game_mgr.player_stats.inventory.append("velluto_baton")

	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Acquired: Velluto's Baton (+2 damage, unique swing)")


func _unlock_achievement() -> void:
	# Persist achievement in save data via stats tracking
	var save_mgr = get_node_or_null("/root/SaveManager")
	if save_mgr and save_mgr.has_method("unlock_achievement"):
		save_mgr.unlock_achievement(ACHIEVEMENT_ID)

	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Achievement Unlocked: Standing Ovation — Silenced the last conductor.")

	achievement_unlocked.emit(ACHIEVEMENT_ID)
