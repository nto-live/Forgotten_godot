# scripts/hazards/drop_off_cliff.gd
# Drop-off cliff KillZone for the Mountain Road leg.
# Area2D that kills the player on overlap and returns them to the inbound entrance
# via LegManager's death-respawn system.
class_name DropOffCliff
extends Area2D

signal player_fell

## Optional delay before triggering death (for fall animation).
@export var death_delay := 0.2


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	monitoring = true
	collision_layer = 0
	collision_mask = 1  # Player layer


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	if body.is_dead:
		return
	player_fell.emit()
	# Brief delay for visual feedback, then kill the player
	if death_delay > 0.0:
		await get_tree().create_timer(death_delay).timeout
	# Apply lethal damage — this triggers the player's died signal,
	# which LegManager listens to for respawn-at-entrance behavior.
	if body and not body.is_dead:
		var stats = body.stats if body.has_node("PlayerStats") else null
		if stats and stats.has_method("take_damage"):
			stats.take_damage(9999)
		else:
			# Fallback: emit died directly
			body.is_dead = true
			body.velocity = Vector2.ZERO
			body.died.emit()
