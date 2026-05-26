# scripts/hazards/falling_snow.gd
# Falling snow vision-occlusion hazard for the Mountain Road leg.
# Uses CanvasModulate to reduce visibility and applies a slow effect to the player.
class_name FallingSnow
extends Node2D

signal player_entered_snow
signal player_exited_snow

## How much to slow the player (multiplier, e.g. 0.6 = 60% speed).
@export var slow_multiplier := 0.6
## The color modulation applied to reduce visibility (darker = less visible).
@export var visibility_color := Color(0.5, 0.55, 0.65, 1.0)

@onready var trigger_area: Area2D = $TriggerArea
@onready var canvas_modulate: CanvasModulate = $CanvasModulate

var _player_ref: WeakRef = WeakRef.new()
var _original_speed_multiplier := 1.0
var _is_active := false


func _ready() -> void:
	# Setup CanvasModulate — starts disabled until player enters
	if canvas_modulate:
		canvas_modulate.color = Color.WHITE  # No effect initially
		canvas_modulate.visible = false

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_ref = weakref(body)
	_is_active = true
	_original_speed_multiplier = body.speed_multiplier
	# Apply slow effect
	body.set_speed_multiplier(_original_speed_multiplier * slow_multiplier)
	# Enable vision occlusion
	if canvas_modulate:
		canvas_modulate.visible = true
		canvas_modulate.color = visibility_color
	player_entered_snow.emit()


func _on_body_exited(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_is_active = false
	# Restore player speed
	body.set_speed_multiplier(_original_speed_multiplier)
	# Disable vision occlusion
	if canvas_modulate:
		canvas_modulate.color = Color.WHITE
		canvas_modulate.visible = false
	_player_ref = WeakRef.new()
	player_exited_snow.emit()
