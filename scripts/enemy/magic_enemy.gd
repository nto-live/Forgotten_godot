class_name MagicEnemy
extends EnemyBase

const VARIANT_MAX := 20
const BASE_SPEED := 24.0
const BASE_HEALTH := 2
const BASE_DAMAGE := 1
const BASE_XP := 9
const BASE_CASH := 4
const BASE_DETECTION := 150.0
const BASE_ATTACK_RANGE := 110.0

var variant_id := 1
var oscillation_offset := 0.0

func _ready() -> void:
	super._ready()
	variant_id = _parse_variant_id()
	health = BASE_HEALTH + int((variant_id + 2) / 4)
	damage = BASE_DAMAGE + int((variant_id + 1) / 4)
	move_speed = BASE_SPEED + variant_id * 1.3
	detection_range = BASE_DETECTION + variant_id * 1.3
	attack_range = BASE_ATTACK_RANGE + variant_id * 1.1
	xp_reward = BASE_XP + variant_id * 2
	cash_reward = BASE_CASH + variant_id
	attack_cooldown = clamp(1.3 - variant_id * 0.025, 0.45, 1.3)
	current_health = health
	oscillation_offset = randf_range(0.0, TAU)

	if sprite:
		sprite.modulate = Color(0.7, 0.35 + variant_id * 0.01, 0.9, 1.0)


func _ai_behavior(delta: float) -> void:
	var player := _find_player()
	if player:
		var dist := global_position.distance_to(player.global_position)
		if dist <= detection_range:
			var to_player := player.global_position - global_position
			if dist > attack_range * 0.9:
				velocity = to_player.normalized() * move_speed
			else:
				velocity.x = sign(to_player.x) * move_speed * 0.25
				velocity.y = sin(OS.get_ticks_msec() / 300.0 + oscillation_offset) * 16.0
			if time_since_last_attack >= attack_cooldown:
				_cast_spell(player)
				time_since_last_attack = 0.0
			return

	# Fallback to base patrol if the player is out of range.
	_idle_patrol(delta)


func _cast_spell(player: Node2D) -> void:
	var projectile := Area2D.new()
	projectile.name = "MagicOrb"
	var scene_root := get_tree().current_scene
	if scene_root:
		scene_root.add_child(projectile)
	projectile.global_position = global_position + Vector2(0, -6)

	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape := CircleShape2D.new()
	shape.radius = 3.5
	col.shape = shape
	projectile.add_child(col)

	var spr := Sprite2D.new()
	spr.name = "Sprite2D"
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	for x in range(6):
		for y in range(6):
			img.set_pixel(x, y, Color(0.9, 0.35, 0.95, 1.0))
	spr.texture = ImageTexture.create_from_image(img)
	projectile.add_child(spr)

	projectile.collision_layer = 2
	projectile.collision_mask = 1

	var direction := (player.global_position - global_position).normalized()
	var travel_distance := 220.0 + variant_id * 4.0
	var flight_time := travel_distance / 160.0

	var tween := projectile.create_tween()
	tween.tween_property(projectile, "global_position", global_position + direction * travel_distance, flight_time)
	tween.tween_callback(projectile.queue_free)

	projectile.body_entered.connect(func(body: Node2D) -> void:
		if body.has_method("apply_hit"):
			body.apply_hit(damage, direction * GameConfig.ENEMY_KNOCKBACK_FORCE * 4.5)
			projectile.queue_free()
	)


func _parse_variant_id() -> int:
	var raw := name
	if raw.empty():
		return 1
	var suffix := raw.substr(max(0, raw.length() - 2), 2)
	var parsed := suffix.to_int()
	if parsed < 1 or parsed > VARIANT_MAX:
		parsed = 1
	return parsed
