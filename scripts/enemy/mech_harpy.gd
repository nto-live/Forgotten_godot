class_name MechHarpy
extends EnemyBase
## Mechanized Harpy — violent flying enemy that races back and forth above the player
## then swoops down with razor claws. Fast, aggressive, and hard to hit.

enum State { FLYING, SWOOPING, RECOVERING }

const FLY_SPEED := 130.0
const SWOOP_SPEED := 180.0
const SWOOP_COOLDOWN := 2.0
const SWOOP_DAMAGE := 2
const FLY_HEIGHT := 50.0  # Pixels above the player
const RECOVER_DURATION := 0.6

var state := State.FLYING
var fly_direction := 1.0
var swoop_timer := 0.0
var state_timer := 0.0
var _swoop_target := Vector2.ZERO
var _swoop_start := Vector2.ZERO


func _ready() -> void:
	super._ready()
	health = 4
	damage = SWOOP_DAMAGE
	move_speed = FLY_SPEED
	detection_range = 200.0
	attack_range = 200.0
	xp_reward = GameConfig.MECH_HARPY_XP
	cash_reward = GameConfig.MECH_HARPY_CASH
	current_health = health
	attack_cooldown = SWOOP_COOLDOWN

	# Flying — no ground collision
	collision_mask = 0

	# Metallic purple tint
	self.modulate = Color(0.6, 0.2, 0.8)

	# Start flying
	fly_direction = 1.0 if randf() > 0.5 else -1.0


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
	_update_sprite_direction()
	_update_eye_tracking()


func _ai_behavior(delta: float) -> void:
	var player := _find_player()

	match state:
		State.FLYING:
			if not player:
				# Fly back and forth
				global_position.x += fly_direction * FLY_SPEED * delta
				if global_position.x < 20.0:
					fly_direction = 1.0
				elif global_position.x > 300.0:
					fly_direction = -1.0
				return

			# Fly aggressively above the player, racing left and right
			var target_y := player.global_position.y - FLY_HEIGHT
			global_position.y = lerpf(global_position.y, target_y, 4.0 * delta)

			# Race back and forth above the player
			global_position.x += fly_direction * FLY_SPEED * delta

			# Bounce off arena edges
			if global_position.x < 20.0:
				fly_direction = 1.0
			elif global_position.x > 300.0:
				fly_direction = -1.0

			# Randomly reverse direction for erratic movement
			if randf() < 0.02:
				fly_direction = -fly_direction

			# Swoop when above the player and cooldown is ready
			swoop_timer += delta
			var x_dist := absf(global_position.x - player.global_position.x)
			if swoop_timer >= SWOOP_COOLDOWN and x_dist < 30.0:
				_start_swoop(player)

		State.SWOOPING:
			# Dive toward the target at high speed
			var dir := (_swoop_target - _swoop_start).normalized()
			global_position += dir * SWOOP_SPEED * delta

			# Check if we reached the target
			var dist := global_position.distance_to(_swoop_target)
			if dist < 10.0:
				_start_recover()

			# Check collision with player during swoop
			if player:
				var player_dist := global_position.distance_to(player.global_position)
				if player_dist < 14.0:
					var kb_dir := (player.global_position - global_position).normalized()
					player.apply_hit(SWOOP_DAMAGE, kb_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 10.0)
					_start_recover()

			# Check collision with rescue NPCs
			var npcs := get_tree().get_nodes_in_group("rescue_npc")
			for npc in npcs:
				if not is_instance_valid(npc):
					continue
				var npc_node := npc as Node2D
				if not npc_node:
					continue
				var npc_dist := global_position.distance_to(npc_node.global_position)
				if npc_dist < 14.0 and npc_node.has_method("take_damage"):
					npc_node.take_damage(SWOOP_DAMAGE)
					_start_recover()
					break

		State.RECOVERING:
			# Float back up after swooping
			state_timer -= delta
			var target_y := global_position.y - 80.0
			global_position.y = lerpf(global_position.y, target_y, 3.0 * delta)
			if state_timer <= 0.0:
				state = State.FLYING
				swoop_timer = 0.0


func _start_swoop(player: Node2D) -> void:
	state = State.SWOOPING
	_swoop_start = global_position
	_swoop_target = player.global_position
	AudioManager.play_sfx("hit")


func _start_recover() -> void:
	state = State.RECOVERING
	state_timer = RECOVER_DURATION
