class_name SmokeMystic
extends EnemyBase
## Teleporting ranged enemy. Appears, fires a projectile, then disappears.
## Fast attack-cooldown cycle. Low HP with brief vulnerability while visible.

enum State { HIDDEN, APPEARING, ATTACKING, DISAPPEARING }

const APPEAR_DURATION := 0.3
const VISIBLE_DURATION := 0.8
const DISAPPEAR_DURATION := 0.3
const HIDDEN_DURATION := 1.5
const TELEPORT_RANGE := 100.0
const PROJECTILE_SPEED := 120.0

var state := State.HIDDEN
var state_timer := 0.5  # Start with short delay before first appear
var is_vulnerable := false


func _ready() -> void:
	super._ready()
	health = 2
	damage = 1
	move_speed = 50.0  # Drifts while visible
	xp_reward = GameConfig.SMOKE_MYSTIC_XP
	cash_reward = GameConfig.SMOKE_MYSTIC_CASH
	current_health = health
	attack_range = 140.0
	detection_range = 180.0
	
	# Don't collide with ground — flies/floats
	collision_mask = 0
	
	# Give a distinct purple tint so it's visually different from other enemies
	if sprite:
		sprite.modulate = Color(0.7, 0.3, 1.0)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	# Safety: kill if somehow fell off world
	if global_position.y > 300.0:
		_die_silent()
		return

	time_since_last_attack += delta

	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0:
			is_stunned = false
		velocity = Vector2.ZERO
	else:
		_ai_behavior(delta)

	# No gravity, no move_and_slide — movement handled directly in _ai_behavior
	_update_sprite_direction()
	_update_eye_tracking()


func _ai_behavior(delta: float) -> void:
	state_timer -= delta

	match state:
		State.HIDDEN:
			is_vulnerable = false
			velocity = Vector2.ZERO
			if sprite:
				sprite.modulate.a = 0.0
			if state_timer <= 0.0:
				_teleport_near_player()
				_change_state(State.APPEARING, APPEAR_DURATION)

		State.APPEARING:
			# Fade in while drifting upward
			is_vulnerable = false
			velocity = Vector2(0, -30.0)
			if sprite:
				var progress := 1.0 - (state_timer / APPEAR_DURATION)
				sprite.modulate.a = clampf(progress, 0.0, 1.0)
			if state_timer <= 0.0:
				_change_state(State.ATTACKING, VISIBLE_DURATION)
				is_vulnerable = true

		State.ATTACKING:
			# Visible and vulnerable — fly around and fire projectile
			if sprite:
				sprite.modulate.a = 1.0
			# Float/drift toward player while attacking
			var player := _find_player()
			if player:
				var dir := (player.global_position - global_position).normalized()
				velocity = dir * move_speed
				# Bob up and down for a floating feel
				velocity.y += sin(state_timer * 6.0) * 20.0
			else:
				velocity = Vector2(0, sin(state_timer * 6.0) * 20.0)
			if state_timer <= VISIBLE_DURATION * 0.5 and time_since_last_attack >= 0.4:
				_fire_projectile_at_player()
				time_since_last_attack = 0.0
			if state_timer <= 0.0:
				_change_state(State.DISAPPEARING, DISAPPEAR_DURATION)

		State.DISAPPEARING:
			is_vulnerable = false
			# Drift upward as it fades out
			velocity = Vector2(0, -40.0)
			if sprite:
				var progress := state_timer / DISAPPEAR_DURATION
				sprite.modulate.a = clampf(progress, 0.0, 1.0)
			if state_timer <= 0.0:
				velocity = Vector2.ZERO
				_change_state(State.HIDDEN, HIDDEN_DURATION)

	# Apply movement (no gravity for flying enemy)
	global_position += velocity * delta


func _change_state(new_state: State, duration: float) -> void:
	state = new_state
	state_timer = duration


func _teleport_near_player() -> void:
	var player := _find_player()
	if not player:
		return
	var offset_x := randf_range(-TELEPORT_RANGE, TELEPORT_RANGE)
	var target_x := player.global_position.x + offset_x
	# Teleport above the player for aerial attacks
	var target_y := player.global_position.y - randf_range(40.0, 80.0)
	global_position = Vector2(target_x, target_y)


func _fire_projectile_at_player() -> void:
	var player := _find_player()
	if not player:
		return

	var proj := Area2D.new()
	proj.name = "MysticProjectile"
	var scene_root := get_tree().current_scene
	if not scene_root:
		proj.queue_free()
		return
	scene_root.add_child(proj)
	proj.global_position = global_position

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 3.0
	col.shape = shape
	proj.add_child(col)

	var spr := Sprite2D.new()
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.6, 0.2, 0.8))
	spr.texture = ImageTexture.create_from_image(img)
	proj.add_child(spr)

	proj.collision_layer = 2
	proj.collision_mask = 1

	var dir := (player.global_position - global_position).normalized()
	var proj_damage := damage

	# Movement via script-like tween
	var tween := proj.create_tween()
	var end_pos := global_position + dir * 200.0
	tween.tween_property(proj, "global_position", end_pos, 200.0 / PROJECTILE_SPEED)
	tween.tween_callback(proj.queue_free)

	proj.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			body.apply_hit(proj_damage, dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 8.0)
			proj.queue_free()
	)


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	# Only take damage while vulnerable (visible)
	if not is_vulnerable:
		return
	super.take_damage(damage_amount, knockback)
