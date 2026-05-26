class_name BoneSoldier
extends EnemyBase
## Skeletal sentinel that walks on the ground and fires laser beams from its eyes.
## Always visible, always vulnerable. Periodically stops, charges up (eyes glow red),
## then shoots a horizontal laser toward Charlie.

const LASER_CHARGE_TIME := 1.2
const LASER_DURATION := 0.4
const LASER_COOLDOWN := 2.0
const LASER_RANGE := 300.0
const LASER_WIDTH := 4.0

enum State { WALKING, CHARGING, FIRING, COOLDOWN }

var state := State.WALKING
var state_timer := 0.0
var _laser_beam: Node2D = null


func _ready() -> void:
	super._ready()
	health = 4
	damage = 2
	move_speed = 30.0
	xp_reward = GameConfig.BONE_SOLDIER_XP
	cash_reward = GameConfig.BONE_SOLDIER_CASH
	current_health = health
	attack_range = LASER_RANGE
	detection_range = LASER_RANGE
	self.modulate = Color(0.9, 0.9, 0.8)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Kill enemies that fall off the world
	if global_position.y > 300.0:
		_die_silent()
		return

	time_since_last_attack += delta

	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0:
			is_stunned = false
		velocity.x = 0.0
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	_ai_behavior(delta)

	# Always apply gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	move_and_slide()
	_update_sprite_direction()


func _ai_behavior(delta: float) -> void:
	state_timer -= delta
	var player := _find_player()

	match state:
		State.WALKING:
			# Walk toward player, switch to charging when in range
			if player:
				var dist := global_position.distance_to(player.global_position)
				if dist <= detection_range:
					var dir: float = sign(player.global_position.x - global_position.x)
					velocity.x = dir * move_speed
					# Start charging when reasonably close
					if dist <= LASER_RANGE * 0.8:
						velocity.x = 0.0
						_change_state(State.CHARGING, LASER_CHARGE_TIME)
				else:
					_idle_patrol(delta)
			else:
				_idle_patrol(delta)

		State.CHARGING:
			velocity.x = 0.0
			_update_charge_visual()
			if state_timer <= 0.0:
				_fire_laser(player)
				_change_state(State.FIRING, LASER_DURATION)

		State.FIRING:
			velocity.x = 0.0
			if state_timer <= 0.0:
				_end_laser()
				_change_state(State.COOLDOWN, LASER_COOLDOWN)

		State.COOLDOWN:
			velocity.x = 0.0
			if state_timer <= 0.0:
				state = State.WALKING


func _change_state(new_state: State, duration: float) -> void:
	state = new_state
	state_timer = duration


func _update_charge_visual() -> void:
	if not _left_eye or not _right_eye:
		return
	var pulse := (sin(state_timer * 12.0) + 1.0) * 0.5
	var glow_color := Color(1.0, pulse * 0.3, pulse * 0.3)
	_left_eye.modulate = glow_color
	_right_eye.modulate = glow_color


func _fire_laser(player: Node2D) -> void:
	if not player:
		return
	if not is_inside_tree():
		return

	if _left_eye:
		_left_eye.modulate = Color(1.0, 0.0, 0.0)
	if _right_eye:
		_right_eye.modulate = Color(1.0, 0.0, 0.0)

	var dir: float = sign(player.global_position.x - global_position.x)
	if dir == 0:
		dir = 1.0

	_laser_beam = Node2D.new()
	_laser_beam.name = "LaserBeam"
	var scene_root := get_tree().current_scene
	if not scene_root:
		_laser_beam.queue_free()
		_laser_beam = null
		return
	scene_root.add_child(_laser_beam)
	_laser_beam.global_position = global_position + Vector2(0, -12.0)  # Fire from eye level

	# Laser visual
	var beam_sprite := Sprite2D.new()
	var img := Image.create(int(LASER_RANGE), int(LASER_WIDTH), false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 0.1, 0.0, 0.9))
	for x in range(int(LASER_RANGE)):
		img.set_pixel(x, int(LASER_WIDTH * 0.5), Color(1.0, 0.8, 0.2))
		if LASER_WIDTH > 2:
			img.set_pixel(x, int(LASER_WIDTH * 0.5) - 1, Color(1.0, 0.5, 0.1))
	beam_sprite.texture = ImageTexture.create_from_image(img)
	beam_sprite.centered = false
	if dir < 0:
		beam_sprite.position = Vector2(-LASER_RANGE, -LASER_WIDTH * 0.5)
	else:
		beam_sprite.position = Vector2(0, -LASER_WIDTH * 0.5)
	beam_sprite.z_index = 8
	_laser_beam.add_child(beam_sprite)

	# Hitbox
	var area := Area2D.new()
	area.collision_layer = 2
	area.collision_mask = 1
	_laser_beam.add_child(area)

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(LASER_RANGE, LASER_WIDTH + 4.0)
	col.shape = shape
	col.position = Vector2(dir * LASER_RANGE * 0.5, 0)
	area.add_child(col)

	var laser_damage := damage
	area.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			var kb_dir := Vector2(dir, -0.3).normalized()
			body.apply_hit(laser_damage, kb_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 8.0)
	)

	AudioManager.play_sfx("attack")


func _end_laser() -> void:
	if is_instance_valid(_laser_beam):
		_laser_beam.queue_free()
		_laser_beam = null
	if _left_eye:
		_left_eye.modulate = Color.WHITE
	if _right_eye:
		_right_eye.modulate = Color.WHITE


func die() -> void:
	_end_laser()
	super.die()


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	super.take_damage(damage_amount, knockback)
	# Interrupt charging/firing on hit
	if state == State.CHARGING or state == State.FIRING:
		_end_laser()
		_change_state(State.COOLDOWN, LASER_COOLDOWN * 0.5)
