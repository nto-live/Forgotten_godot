# scripts/level/blocker_ability_gate.gd
extends StaticBody2D
## Double-Jump Ability blocker. solid wall that disappears if player possesses the "DoubleJump" boots.

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	if not interaction_area.body_entered.is_connected(_on_body_entered):
		interaction_area.body_entered.connect(_on_body_entered)
	_check_status()


func _check_status() -> void:
	var stats = GameManager.player_stats
	if stats and stats.has_method("has_item") and stats.has_item("DoubleJump"):
		# Player can double jump, disable physical wall
		collision_shape.disabled = true
		visible = false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		var stats = GameManager.player_stats
		if stats and stats.has_method("has_item") and stats.has_item("DoubleJump"):
			collision_shape.disabled = true
			visible = false
			var dialogue_ui = get_node_or_null("/root/DialogueUI")
			if dialogue_ui and dialogue_ui.has_method("show_message"):
				dialogue_ui.show_message("Double Jump boots activated. You scaled the wall easily!")
		else:
			var dialogue_ui = get_node_or_null("/root/DialogueUI")
			if dialogue_ui and dialogue_ui.has_method("show_message"):
				dialogue_ui.show_message("This sheer wall is too high to scale. I'd need DoubleJump boots or another way to scale it.")
