class_name MirrorPhantom
extends EnemyBase
## Flying enemy that mirrors the player's X movement and periodically dashes down.
## Semi-transparent and invulnerable while floating. Only vulnerable during the dash.
## Stays at a fixed Y height above the player, moves opposite to player X movement.

enum State { FLOATING, DASH_WINDUP, DASHING, RETURNING }

const FLOAT_HEIGHT := 64.0  # Pixels above the player
const DASH_SPEED := 200.0
const DASH_WINDUP_DURATION := 0.3
const RETURN_SPEED := 100.0
const DASH_INTERVAL := 3.0

var state := State.FLOATING
var state_timer := 0.0
var _dash_timer := 0.0
var _dash_target := Vector2.ZERO
var _return_target_y := 0.0
var _last_player_x := 0.0
var _is_vulnerable := false


func _ready() -> void:
	super._ready()
	health = 3
	damage = 2
	move_speed = 80.0
	detection_range = 200.0
	attack_range = 200.0
	xp_reward = GameConfig.MIRROR_PHANTOM_XP
	cash_reward = GameConfig.MIRROR_PHANTOM_CASH
	current_health = health
	attack_cooldown = DASH_INTERVAL

	# Flying enemy — don't collide with ground
	collision_mask = 0

	self.modulate = Color(0.7, 0.9, 1.0)
	self.modulate.a = 0.5
	_is_vulnerable = false

	# Initialize position above where we are
	var player := _find_player()
	if player:
		_last_player_x = player.global_position.x
		global_position.y = player.global_position.y - FLOAT_HEIGHT


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	if global_position.y > 300.0:
		_die_silent()
		return

	time_since_last_attack += delta

	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0:
			is_stunned = false
		return

	_ai_behavior(delta)

	# No gravity for flying enemy — movement handled directly
	_update_sprite_direction()
	_update_eye_tracking()


func _ai_behavior(delta: float) -> void:
	var player := _find_player()

	match state:
		State.FLOATING:
			_is_vulnerable = false
			self.modulate.a = 0.5

			if player:
				# Mirror the player's X movement (move opposite direction)
				var player_dx := player.global_position.x - _last_player_x
				_last_player_x = player.global_position.x

				# Move in the opposite X direction the player moved
				global_position.x -= player_dx

				# Stay at fixed height above player
				var target_y := player.global_position.y - FLOAT_HEIGHT
				global_position.y = lerpf(global_position.y, target_y, 5.0 * delta)

				# Clamp to level bounds
				global_position.x = clampf(global_position.x, 16.0, 304.0)

			_dash_timer += delta
			if _dash_timer >= DASH_INTERVAL and player:
				_start_dash_windup(player)

		State.DASH_WINDUP:
			# Brief pause before dashing — flash to signal attack
			state_timer -= delta
			# Flicker between transparent and opaque
			self.modulate.a = 0.5 + 0.5 * absf(sin(state_timer * 20.0))
			if state_timer <= 0.0:
				_start_dash()

		State.DASHING:
			_is_vulnerable = true
			self.modulate.a = 1.0

			# Move toward dash target at high speed
			var dir := (_dash_target - global_position).normalized()
			global_position += dir * DASH_SPEED * delta

			# Check if we reached the target or passed it
			var dist := global_position.distance_to(_dash_target)
			if dist < 8.0:
				_start_return()

			# Check collision with player during dash
			if player:
				var player_dist := global_position.distance_to(player.global_position)
				if player_dist < 16.0:
					var kb_dir := (player.global_position - global_position).normalized()
					player.apply_hit(damage, kb_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 8.0)
					_start_return()

			# Check collision with rescue NPCs during dash
			var npcs := get_tree().get_nodes_in_group("rescue_npc")
			for npc in npcs:
				if not is_instance_valid(npc):
					continue
				var npc_node := npc as Node2D
				if not npc_node:
					continue
				var npc_dist := global_position.distance_to(npc_node.global_position)
				if npc_dist < 16.0 and npc_node.has_method("take_damage"):
					npc_node.take_damage(damage)
					_start_return()
					break

		State.RETURNING:
			_is_vulnerable = false
			self.modulate.a = 0.5

			# Float back up to position above player
			var target_y := _return_target_y
			if player:
				target_y = player.global_position.y - FLOAT_HEIGHT
				_last_player_x = player.global_position.x

			var dir := Vector2(0, target_y - global_position.y).normalized()
			global_position.y += dir.y * RETURN_SPEED * delta

			# Once we're close to target height, resume floating
			if absf(global_position.y - target_y) < 4.0:
				state = State.FLOATING
				_dash_timer = 0.0


func _start_dash_windup(player: Node2D) -> void:
	state = State.DASH_WINDUP
	state_timer = DASH_WINDUP_DURATION
	_dash_target = player.global_position


func _start_dash() -> void:
	state = State.DASHING
	AudioManager.play_sfx("hit")


func _start_return() -> void:
	state = State.RETURNING
	var player := _find_player()
	if player:
		_return_target_y = player.global_position.y - FLOAT_HEIGHT
	else:
		_return_target_y = global_position.y - FLOAT_HEIGHT


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	# Only vulnerable during the dash
	if not _is_vulnerable:
		return
	super.take_damage(damage_amount, knockback)
