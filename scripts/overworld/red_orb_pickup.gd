extends Area2D
## A world-placed Red Orb that appears when enemies die.
## Purely cosmetic — fades out on its own after a short time. Cannot be picked up.

@export var amount: int = 1

## How long the orb stays visible before fading (seconds).
@export var lifetime: float = 1.5


func _ready() -> void:
	# Disable all collision so the player can't pick it up
	collision_layer = 0
	collision_mask = 0
	set_deferred("monitorable", false)
	set_deferred("monitoring", false)

	# Start the auto-disappear timer
	_start_fade_timer()


func _start_fade_timer() -> void:
	var tween := create_tween()
	# Stay visible for the lifetime duration, then fade out
	tween.tween_interval(lifetime)
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	tween.tween_callback(queue_free)
