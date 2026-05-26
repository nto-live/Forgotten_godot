# scripts/hazards/falling_cable_section.gd
# Falling cable section hazard for the Lift Cable leg.
# A timed Node2D that removes platform sections after a delay, forcing the player
# to move quickly or fall. Platforms regenerate after a cooldown.
class_name FallingCableSection
extends Node2D

signal section_fell
signal section_restored

## Time in seconds before the platform section falls after the player steps on it.
@export var fall_delay := 1.2
## Time in seconds before the platform section regenerates after falling.
@export var restore_delay := 4.0
## Damage dealt to the player if they are still on the section when it falls.
@export var fall_damage := 2

@onready var platform_body: StaticBody2D = $PlatformBody
@onready var trigger_area: Area2D = $TriggerArea

var _fall_timer: float = -1.0
var _restore_timer: float = -1.0
var _is_fallen := false
var _player_on_platform := false


func _ready() -> void:
	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _physics_process(delta: float) -> void:
	# Handle fall countdown
	if _fall_timer > 0.0:
		_fall_timer -= delta
		if _fall_timer <= 0.0:
			_trigger_fall()

	# Handle restore countdown
	if _restore_timer > 0.0:
		_restore_timer -= delta
		if _restore_timer <= 0.0:
			_restore_platform()


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_on_platform = true
	# Start the fall countdown if not already falling
	if not _is_fallen and _fall_timer < 0.0:
		_fall_timer = fall_delay


func _on_body_exited(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_player_on_platform = false


func _trigger_fall() -> void:
	_is_fallen = true
	_fall_timer = -1.0

	# Disable the platform collision so the player falls through
	if platform_body:
		platform_body.visible = false
		platform_body.process_mode = Node.PROCESS_MODE_DISABLED
		# Disable collision
		for child in platform_body.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", true)

	# Deal damage if the player is still on the platform
	if _player_on_platform:
		var player := _get_player()
		if player and player.has_method("take_damage"):
			player.take_damage(fall_damage)

	section_fell.emit()

	# Start restore timer
	_restore_timer = restore_delay


func _restore_platform() -> void:
	_is_fallen = false
	_restore_timer = -1.0

	# Re-enable the platform
	if platform_body:
		platform_body.visible = true
		platform_body.process_mode = Node.PROCESS_MODE_INHERIT
		for child in platform_body.get_children():
			if child is CollisionShape2D:
				child.set_deferred("disabled", false)

	section_restored.emit()


func _get_player() -> Node:
	var tree := get_tree()
	if tree:
		var players := tree.get_nodes_in_group("player")
		if players.size() > 0:
			return players[0]
	return null
