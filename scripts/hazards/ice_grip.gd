# scripts/hazards/ice_grip.gd
# Ice grip hazard for the Lift Cable leg.
# An Area2D that freezes the player's movement when they enter. The player must
# perform a timed jump release (press and release jump within a window) to break free.
# Failure to escape within the time limit deals damage.
class_name IceGrip
extends Area2D

signal player_gripped
signal player_escaped
signal player_damaged

## Time window in seconds the player has to perform the timed jump release.
@export var escape_window := 2.0
## Damage dealt if the player fails to escape in time.
@export var fail_damage := 3
## The required hold duration for the jump button (seconds) to count as a valid release.
@export var required_hold_time := 0.3
## Maximum hold time — holding longer than this fails the escape.
@export var max_hold_time := 0.8

var _player_ref: WeakRef = WeakRef.new()
var _is_gripping := false
var _grip_timer := 0.0
var _jump_hold_timer := 0.0
var _is_holding_jump := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	monitoring = true
	collision_layer = 0
	collision_mask = 1  # Player layer


func _physics_process(delta: float) -> void:
	if not _is_gripping:
		return

	var player = _player_ref.get_ref()
	if player == null:
		_is_gripping = false
		return

	# Freeze the player's movement while gripped
	if player is CharacterBody2D:
		player.velocity = Vector2.ZERO

	# Track escape window
	_grip_timer += delta
	if _grip_timer >= escape_window:
		_fail_escape(player)
		return

	# Track jump hold for timed release
	if Input.is_action_pressed("jump"):
		if not _is_holding_jump:
			_is_holding_jump = true
			_jump_hold_timer = 0.0
		_jump_hold_timer += delta
		# If held too long, it's a failed attempt
		if _jump_hold_timer > max_hold_time:
			_is_holding_jump = false
			_jump_hold_timer = 0.0
	elif _is_holding_jump:
		# Jump was released — check if hold duration is in the valid window
		_is_holding_jump = false
		if _jump_hold_timer >= required_hold_time and _jump_hold_timer <= max_hold_time:
			_succeed_escape(player)
		_jump_hold_timer = 0.0


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	if _is_gripping:
		return
	_player_ref = weakref(body)
	_is_gripping = true
	_grip_timer = 0.0
	_jump_hold_timer = 0.0
	_is_holding_jump = false
	player_gripped.emit()


func _on_body_exited(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	_release()


func _succeed_escape(player: Node) -> void:
	_release()
	# Give the player a small upward boost to escape
	if player is CharacterBody2D:
		player.velocity.y = -GameConfig.PLAYER_JUMP_FORCE * 0.6
	player_escaped.emit()


func _fail_escape(player: Node) -> void:
	# Deal damage and release
	if player.has_method("take_damage"):
		player.take_damage(fail_damage)
	_release()
	player_damaged.emit()


func _release() -> void:
	_is_gripping = false
	_grip_timer = 0.0
	_jump_hold_timer = 0.0
	_is_holding_jump = false
	_player_ref = WeakRef.new()
