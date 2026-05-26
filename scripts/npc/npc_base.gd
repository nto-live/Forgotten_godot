class_name NPCBase
extends CharacterBody2D
## Base NPC class with interaction and dialogue support.
## Integrates with DialogueManager for conversation flow.

signal interaction_started
signal interaction_ended

enum PresenceContext { OVERWORLD, SIDE_SCROLLER_MISSION, ONE_TIME_ENCOUNTER }

@export var npc_name := "NPC"
@export var npc_id := ""  ## Used to look up dialogue data. Falls back to npc_name.lowercase().
@export var dialogue_lines: Array[String] = []
@export var interaction_range := 24.0
@export var presence_context: PresenceContext = PresenceContext.OVERWORLD
@export var roles: Array[String] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var interaction_area: Area2D = $InteractionArea

var player_in_range := false
var is_interacting := false


func _ready() -> void:
	if interaction_area:
		interaction_area.body_entered.connect(_on_body_entered)
		interaction_area.body_exited.connect(_on_body_exited)

	# Default npc_id from name if not set
	if npc_id.is_empty():
		npc_id = npc_name.to_lower().replace(" ", "_")

	# Listen for dialogue end to clean up interaction state
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


func _process(_delta: float) -> void:
	if player_in_range and Input.is_action_just_pressed("interact") and not is_interacting:
		start_interaction()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false


func start_interaction() -> void:
	is_interacting = true
	interaction_started.emit()

	# Try to start dialogue through the manager
	var started := DialogueManager.start_dialogue(npc_id)
	if not started:
		# No dialogue data found — fall back to legacy behavior
		_fallback_interaction()
		end_interaction()


## Called when DialogueManager signals that dialogue has ended for this NPC.
func _on_dialogue_ended(ended_npc_id: String) -> void:
	if ended_npc_id == npc_id and is_interacting:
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
