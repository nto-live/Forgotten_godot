# scripts/level/blocker_npc_assist_gate.gd
extends StaticBody2D
## NPC Assist blocker. Heavy iron gate that can only be broken if an NPC ally is recruited.

@export var gate_id: String = "heavy_iron_gate"

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	if not interaction_area.body_entered.is_connected(_on_body_entered):
		interaction_area.body_entered.connect(_on_body_entered)
	_check_status()


func _check_status() -> void:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.is_in_leg():
		var state: Dictionary = leg_mgr.leg_states.get(leg_mgr.current_leg_id, {})
		var broken: Array = state.get("roadblocks_broken", [])
		if broken.has(gate_id):
			collision_shape.disabled = true
			visible = false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var leg_mgr = get_node_or_null("/root/LegManager")
		if leg_mgr and leg_mgr.is_in_leg():
			var state: Dictionary = leg_mgr.leg_states.get(leg_mgr.current_leg_id, {})
			var broken: Array = state.get("roadblocks_broken", [])
			if broken.has(gate_id):
				collision_shape.disabled = true
				visible = false
				return
		
		# Check if player has recruited allies
		if GameManager.recruited_allies.size() > 0:
			# Ally breaks it
			var ally_name = GameManager.recruited_allies[0].capitalize()
			collision_shape.disabled = true
			visible = false
			
			# Persist broken state
			if leg_mgr and leg_mgr.is_in_leg():
				var state: Dictionary = leg_mgr.leg_states.get(leg_mgr.current_leg_id, {})
				var broken: Array = state.get("roadblocks_broken", [])
				if not broken.has(gate_id):
					broken.append(gate_id)
					state["roadblocks_broken"] = broken
					leg_mgr.leg_states[leg_mgr.current_leg_id] = state
			
			var dialogue_ui = get_node_or_null("/root/DialogueUI")
			if dialogue_ui and dialogue_ui.has_method("show_message"):
				dialogue_ui.show_message("Your recruited ally steps forward and smashes the heavy gate to splinters!")
		else:
			var dialogue_ui = get_node_or_null("/root/DialogueUI")
			if dialogue_ui and dialogue_ui.has_method("show_message"):
				dialogue_ui.show_message("This heavy gate is sealed shut. A strong recruited NPC ally could help me tear it down.")
