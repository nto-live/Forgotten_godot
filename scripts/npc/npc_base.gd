class_name NPCBase
extends CharacterBody2D
## Base NPC class with interaction, dialogue, and relationship-based favor support.
## Integrates with DialogueManager and RelationshipTracker for conversation flow
## and tier-gated behavior.

signal interaction_started
signal interaction_ended

enum PresenceContext { OVERWORLD, SIDE_SCROLLER_MISSION, ONE_TIME_ENCOUNTER }

@export var npc_name := "NPC"
@export var npc_id := ""  ## Used to look up dialogue data. Falls back to npc_name.lowercase().
@export var dialogue_lines: Array[String] = []
@export var interaction_range := 24.0
@export var presence_context: PresenceContext = PresenceContext.OVERWORLD
@export var roles: Array[String] = []

## Favors this NPC can perform when relationship is high enough.
## Supported values: "heal", "give_ammo", "give_cash_25", "give_cash_50",
##                   "give_xp_100", "open_shortcut"
## Multiple favors are tried in order; the first applicable one fires.
@export var favors: Array[String] = []

## NPC Definition resource (data-driven configuration).
@export var definition: NPCDefinition = null

@onready var sprite: Sprite2D = $Sprite2D
@onready var interaction_area: Area2D = $InteractionArea

var player_in_range := false
var is_interacting := false

## Tracks whether we've already granted the first-talk relationship bump this session.
var _talked_this_session := false

## Schedule system instance for this NPC.
var _schedule_system: ScheduleSystem = null

## Current activity state from schedule.
var current_activity: String = "idle"

## Movement speed for schedule-based movement.
var schedule_move_speed: float = 30.0

## Whether this NPC is currently moving to a scheduled position.
var _moving_to_schedule: bool = false

## Target position from schedule.
var _schedule_target: Vector2 = Vector2.ZERO


func _ready() -> void:
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)

	# Apply NPCDefinition if set
	if definition:
		_apply_definition()

	# Default npc_id from name if not set
	if npc_id.is_empty():
		npc_id = npc_name.to_lower().replace(" ", "_")

	# Initialize schedule system
	_schedule_system = ScheduleSystem.new()

	# Register with NPCManager
	var npc_mgr = get_node_or_null("/root/NPCManager")
	if npc_mgr:
		npc_mgr.register_npc(npc_id, self)

	# Listen for dialogue end to clean up interaction state
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact") and not is_interacting:
		start_interaction()

	# Schedule-based movement
	if _moving_to_schedule and not is_interacting:
		_move_toward_schedule_target(_delta)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false


func start_interaction() -> void:
	is_interacting = true
	interaction_started.emit()

	# Grant a small relationship bump the first time the player talks this session.
	if not _talked_this_session:
		_talked_this_session = true
		RelationshipTracker.change_relationship(npc_id, 1)

	# Try to start dialogue through the manager
	var started := DialogueManager.start_dialogue(npc_id)
	if not started:
		# No dialogue data found — fall back to legacy behavior
		_fallback_interaction()
		end_interaction()


## Called when DialogueManager signals that dialogue has ended for this NPC.
func _on_dialogue_ended(ended_npc_id: String) -> void:
	if ended_npc_id == npc_id and is_interacting:
		# After dialogue, perform a favor if relationship is high enough.
		if can_do_favor():
			do_favor()
		end_interaction()


## Override in subclasses for NPC-specific fallback behavior when no dialogue data exists.
func _fallback_interaction() -> void:
	# Show a simple dialogue line using the DialogueUI autoload directly
	if dialogue_lines.size() > 0:
		var line_text: String = dialogue_lines[randi() % dialogue_lines.size()]
		var fallback_conv := {
			"lines": [{"text": line_text}],
			"choices": []
		}
		get_tree().paused = true
		if DialogueUI and DialogueUI.has_method("open_dialogue"):
			DialogueUI.open_dialogue(npc_id, npc_name, fallback_conv)


func end_interaction() -> void:
	is_interacting = false
	interaction_ended.emit()


## Returns true if this NPC has the given role assigned.
func has_role(role: String) -> bool:
	return roles.has(role)


# ---------------------------------------------------------------------------
# Relationship helpers
# ---------------------------------------------------------------------------

## Returns this NPC's current relationship value.
func get_relationship() -> int:
	return RelationshipTracker.get_relationship(npc_id)


## Returns this NPC's current relationship tier name (e.g. "Friendly").
func get_tier() -> String:
	return RelationshipTracker.get_tier(npc_id)


## Returns true if the player's relationship with this NPC is Friendly or higher.
func can_do_favor() -> bool:
	return favors.size() > 0 and RelationshipTracker.is_at_least_friendly(npc_id)


## Performs the first applicable favor from the favors list.
## Favors are gated by tier: basic favors at Friendly, bigger ones at Trusted/Bonded.
func do_favor() -> void:
	var stats: PlayerStats = GameManager.player_stats
	if not stats:
		return

	var rel := get_relationship()
	var dialogue_ui = get_node_or_null("/root/DialogueUI")

	for favor in favors:
		match favor:
			"heal":
				if rel >= RelationshipTracker.FAVOR_THRESHOLD and stats.life < stats.max_life:
					stats.heal(GameConfig.WOMAN_HEAL_AMOUNT)
					AudioManager.play_sfx("heal")
					_show_favor_message(dialogue_ui, "%s: \"Here, let me patch you up.\"" % npc_name)
					return

			"give_ammo":
				if rel >= RelationshipTracker.TRUSTED_THRESHOLD and stats.ammo < stats.max_ammo:
					stats.restore_ammo(10)
					_show_favor_message(dialogue_ui, "%s: \"Take some ammunition. You'll need it.\"" % npc_name)
					return

			"give_cash_25":
				if rel >= RelationshipTracker.TRUSTED_THRESHOLD:
					stats.add_cash(25)
					_show_favor_message(dialogue_ui, "%s: \"A little something for the road.\"" % npc_name)
					return

			"give_cash_50":
				if rel >= RelationshipTracker.BONDED_THRESHOLD:
					stats.add_cash(50)
					_show_favor_message(dialogue_ui, "%s: \"I've been saving this for someone who deserves it.\"" % npc_name)
					return

			"give_xp_100":
				if rel >= RelationshipTracker.TRUSTED_THRESHOLD:
					stats.add_xp(100)
					_show_favor_message(dialogue_ui, "%s: \"I'll teach you what I know.\"" % npc_name)
					return

			"open_shortcut":
				if rel >= RelationshipTracker.BONDED_THRESHOLD:
					_open_shortcut_for_player()
					_show_favor_message(dialogue_ui, "%s: \"I know a way through. Follow me.\"" % npc_name)
					return


## Displays a short flavor message via DialogueUI if available.
func _show_favor_message(dialogue_ui: Node, message: String) -> void:
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message(message)


## Called when the "open_shortcut" favor fires. Override in subclasses for specific behavior.
func _open_shortcut_for_player() -> void:
	# Default: signal nearby blocker gates that this NPC vouches for the player.
	var gates := get_tree().get_nodes_in_group("npc_assist_gates")
	for gate in gates:
		if gate.has_method("unlock_via_relationship"):
			gate.unlock_via_relationship(npc_id)


# ---------------------------------------------------------------------------
# NPCDefinition Integration
# ---------------------------------------------------------------------------

## Applies an NPCDefinition resource to configure this NPC.
func _apply_definition() -> void:
	if not definition:
		return
	if not definition.id.is_empty():
		npc_id = definition.id
	if not definition.display_name.is_empty():
		npc_name = definition.display_name
	if definition.sprite and sprite:
		sprite.texture = definition.sprite


# ---------------------------------------------------------------------------
# Schedule System
# ---------------------------------------------------------------------------

## Called by NPCManager each tick to update this NPC's schedule.
func update_schedule(game_time: float) -> void:
	if not definition or definition.schedule.is_empty():
		return

	var overrides := _schedule_system._event_overrides if _schedule_system else {}
	var entry := ScheduleSystem.get_active_entry(definition.schedule, game_time, overrides)
	if entry == null:
		_moving_to_schedule = false
		return

	current_activity = entry.activity
	_schedule_target = entry.location

	# Only move if not already at the target
	if not ScheduleSystem.has_arrived(global_position, _schedule_target):
		_moving_to_schedule = true
	else:
		_moving_to_schedule = false
		_on_arrived_at_schedule()


## Moves toward the current schedule target position.
func _move_toward_schedule_target(delta: float) -> void:
	var new_pos := ScheduleSystem.move_toward_target(global_position, _schedule_target, schedule_move_speed, delta)
	global_position = new_pos

	if ScheduleSystem.has_arrived(global_position, _schedule_target):
		_moving_to_schedule = false
		_on_arrived_at_schedule()


## Called when the NPC arrives at their scheduled position.
func _on_arrived_at_schedule() -> void:
	# Override in subclasses for activity-specific behavior
	pass


## Sets an event override on this NPC's schedule.
func set_schedule_override(event_name: String, entry: ScheduleEntry) -> void:
	if _schedule_system:
		_schedule_system.set_event_override(event_name, entry)


## Clears an event override from this NPC's schedule.
func clear_schedule_override(event_name: String) -> void:
	if _schedule_system:
		_schedule_system.clear_event_override(event_name)


# ---------------------------------------------------------------------------
# Job-Type Behavior
# ---------------------------------------------------------------------------

## Returns this NPC's job type from the definition.
func get_job_type() -> String:
	if definition:
		return definition.job_type
	return ""


## Returns true if this NPC has the specified job type.
func is_job_type(job: String) -> bool:
	return get_job_type() == job


# ---------------------------------------------------------------------------
# Cleanup
# ---------------------------------------------------------------------------

func _exit_tree() -> void:
	var npc_mgr = get_node_or_null("/root/NPCManager")
	if npc_mgr:
		npc_mgr.unregister_npc(npc_id)
