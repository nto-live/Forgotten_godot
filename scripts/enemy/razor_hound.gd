class_name RazorHound
extends EnemyBase
## Fast enemy that throws returning blade projectiles and retreats.
## Keeps distance from the player, low HP.

const PREFERRED_DISTANCE := 80.0
const RETREAT_SPEED := 64.0
const BLADE_SPEED := 140.0
const BLADE_ARC_DISTANCE := 100.0

var retreat_timer := 0.0
var is_retreating := false
var blade_active := false


func _ready() -> void:
	super._ready()
	health = 2
	damage = 1
	move_speed = 64.0  # 4 m/s equivalent
	xp_reward = GameConfig.RAZOR_HOUND_XP
	cash_reward = GameConfig.RAZOR_HOUND_CASH
	current_health = health
	attack_cooldown = 1.8
	attack_range = 96.0
	detection_range = 160.0
	self.modulate = Color(1.0, 0.6, 0.2)


func _ai_behavior(delta: float) -> void:
	var player := _find_player()
	if not player:
		_idle_patrol(delta)
		return

	var dist := global_position.distance_to(player.global_position)
	var dir_to_player: float = sign(player.global_position.x - global_position.x)

	# Retreat after attacking
	if is_retreating:
		retreat_timer -= delta
		velocity.x = -dir_to_player * RETREAT_SPEED
		if retreat_timer <= 0.0:
			is_retreating = false
		return

	if dist <= detection_range:
		if dist < PREFERRED_DISTANCE * 0.6:
			# Too close — back away
			velocity.x = -dir_to_player * move_speed
		elif dist <= attack_range and time_since_last_attack >= attack_cooldown:
			# In range — throw blade
			velocity.x = 0.0
			_throw_blade(player)
			time_since_last_attack = 0.0
			is_retreating = true
			retreat_timer = 0.4
		elif dist > PREFERRED_DISTANCE:
			# Approach to preferred distance
			velocity.x = dir_to_player * move_speed
		else:
			# Hold position with slight jitter
			velocity.x = randf_range(-10.0, 10.0)
	else:
		_idle_patrol(delta)


func _throw_blade(player: Node2D) -> void:
	if blade_active:
		return
	blade_active = true

	var blade := Area2D.new()
	blade.name = "RazorBlade"
	get_tree().current_scene.add_child(blade)
	blade.global_position = global_position

	# Collision
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 4.0
	col.shape = shape
	blade.add_child(col)

	# Visual
	var spr := Sprite2D.new()
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.9, 0.6, 0.1))
	spr.texture = ImageTexture.create_from_image(img)
	blade.add_child(spr)

	blade.collision_layer = 2
	blade.collision_mask = 1  # Hit player

	# Blade arc script via tween
	var dir := (player.global_position - global_position).normalized()
	var target_pos := global_position + dir * BLADE_ARC_DISTANCE
	var return_pos := global_position

	var tween := blade.create_tween()
	tween.tween_property(blade, "global_position", target_pos, 0.35).set_ease(Tween.EASE_OUT)
	tween.tween_property(blade, "global_position", return_pos, 0.35).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		blade_active = false
		blade.queue_free()
	)

	blade.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			var kb := dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 8.0
			body.apply_hit(damage, kb)
	)
