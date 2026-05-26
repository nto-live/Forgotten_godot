# scripts/hazards/hanging_snow.gd
# Hanging snow hazard for the Lift Cable leg.
# A StaticBody2D platform made of compacted snow that breaks when the player
# lands on it, causing them to fall through. Regenerates after a cooldown.
class_name HangingSnow
extends StaticBody2D

signal snow_broke
signal snow_restored

## Weight threshold — the player must land (have downward velocity) to break it.
@export var break_velocity_threshold := 50.0
## Time before the snow platform regenerates.
@export var restore_delay := 5.0
## Damage dealt when the snow breaks and the player falls.
@export var break_damage := 1

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var trigger_area: Area2D = $LandingDetector

var _is_broken := false
var _restore_timer := -1.0


func _ready() -> void:
	if trigger_area:
		trigger_area.body_entered.connect(_on_body_landed)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _physics_process(delta: float) -> void:
	if _restore_timer > 0.0:
		_restore_timer -= delta
		if _restore_timer <= 0.0:
			_restore()


func _on_body_landed(body: Node2D) -> void:
	if _is_broken:
		return
	if not body is PlayerSideScroller:
		return

	# Check if the player is falling (landing from above)
	if body is CharacterBody2D:
		if body.velocity.y >= break_velocity_threshold:
			_break_snow(body)


func _break_snow(player: Node2D) -> void:
	_is_broken = true

	# Disable collision so the player falls through
	if collision_shape:
		collision_shape.set_deferred("disabled", true)
	visible = false

	# Deal minor damage
	if player.has_method("take_damage"):
		player.take_damage(break_damage)

	snow_broke.emit()
	_restore_timer = restore_delay


func _restore() -> void:
	_is_broken = false
	_restore_timer = -1.0

	if collision_shape:
		collision_shape.set_deferred("disabled", false)
	visible = true

	snow_restored.emit()
