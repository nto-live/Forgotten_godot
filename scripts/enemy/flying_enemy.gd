class_name FlyingEnemy
extends EnemyBase

const VARIANT_MAX := 20
const BASE_SPEED := 60.0
const BASE_HEALTH := 2
const BASE_DAMAGE := 1
const BASE_XP := 8
const BASE_CASH := 4
const BASE_DETECTION := 140.0
const BASE_ATTACK_RANGE := 130.0

var variant_id := 1
var oscillation_offset := 0.0
var hover_timer := 0.0

func _ready() -> void:
	super._ready()
	variant_id = _parse_variant_id()
	health = BASE_HEALTH + int((variant_id + 1) / 3)
	damage = BASE_DAMAGE + int((variant_id + 2) / 4)
	move_speed = BASE_SPEED + variant_id * 2.0
	detection_range = BASE_DETECTION + variant_id * 1.5
	attack_range = BASE_ATTACK_RANGE
	xp_reward = BASE_XP + variant_id * 2
	cash_reward = BASE_CASH + variant_id
	attack_cooldown = clamp(1.2 - variant_id * 0.03, 0.35, 1.2)
	current_health = health
	collision_mask = 0

	if sprite:
		sprite.modulate = Color(0.3 + variant_id * 0.02, 0.75 - variant_id * 0.01, 1.0, 1.0)

	oscillation_offset = randf_range(0.0, TAU)
	_pick_initial_direction()
	global_position.y = clamp(global_position.y, 24.0, 170.0)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	time_since_last_attack += delta

	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0.0:
			is_stunned = false
		velocity = Vector2.ZERO
	else:
		_ai_behavior(delta)

	global_position += velocity * delta
	_update_sprite_direction()
	_update_eye_tracking()


func _ai_behavior(delta: float) -> void:
	var player := _find_player()
	if player:
		var dist := global_position.distance_to(player.global_position)
		if dist <= detection_range:
			var dir := (player.global_position - global_position).normalized()
			velocity = dir * move_speed
			velocity.y += sin(OS.get_ticks_msec() / 200.0 + oscillation_offset) * 10.0
			if dist <= attack_range and time_since_last_attack >= attack_cooldown:
				_fire_spike(player)
				time_since_last_attack = 0.0
			return

	# Idle hover when the player is not within sight.
	hover_timer += delta
	var wander := Vector2(cos(hover_timer * 0.9 + oscillation_offset), sin(hover_timer * 0.65 + oscillation_offset) * 0.45)
	if wander.length() < 0.1:
		wander = Vector2(1.0, 0.0)
	velocity = wander.normalized() * move_speed * 0.35


func _fire_spike(player: Node2D) -> void:
	var projectile := Area2D.new()
	projectile.name = "FlyingMagicBolt"
	var scene_root := get_tree().current_scene
	if scene_root:
		scene_root.add_child(projectile)
	projectile.global_position = global_position

	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape := CircleShape2D.new()
	shape.radius = 3.0
	col.shape = shape
	projectile.add_child(col)

	var spr := Sprite2D.new()
	spr.name = "Sprite2D"
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	for x in range(6):
		for y in range(6):
			img.set_pixel(x, y, Color(0.4, 0.8, 1.0, 1.0))
	spr.texture = ImageTexture.create_from_image(img)
	projectile.add_child(spr)

	projectile.collision_layer = 2
	projectile.collision_mask = 1

	var dir := (player.global_position - global_position).normalized()
	var travel_distance := 260.0
	var flight_time := travel_distance / 180.0

	var tween := projectile.create_tween()
	tween.tween_property(projectile, "global_position", global_position + dir * travel_distance, flight_time)
	tween.tween_callback(projectile.queue_free)

	projectile.body_entered.connect(func(body: Node2D) -> void:
		if body.has_method("apply_hit"):
			body.apply_hit(damage, dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 3.0)
			projectile.queue_free()
	)


func _pick_initial_direction() -> void:
	fly_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-0.2, 0.2)).normalized()
	if fly_direction.length() < 0.1:
		fly_direction = Vector2(1.0, 0.0)


func _parse_variant_id() -> int:
	var raw := name
	if raw.empty():
		return 1
	var suffix := raw.substr(max(0, raw.length() - 2), 2)
	var parsed := suffix.to_int()
	if parsed < 1 or parsed > VARIANT_MAX:
		parsed = 1
	return parsed
