# scripts/level/blocker_rng_bypass.gd
extends StaticBody2D
## Hidden sequence-break bypass. Physics block that has a hidden 5% chance to unlock on player contact.

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var interaction_area: Area2D = $InteractionArea

func _ready() -> void:
	if not interaction_area.body_entered.is_connected(_on_body_entered):
		interaction_area.body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# Hidden speedrun sequence-break bypass trigger!
		if randf() < 0.05:
			collision_shape.disabled = true
			visible = false
			# Silent success, no dialogue prompt to keep it a secret speedrun Easter egg!
