class_name FireballGunner
extends EnemyBase
## Stationary turret enemy that rapid-fires fireballs directly at the player.
## Stands in place and unleashes a constant stream of fast projectiles.
## Low HP but extremely dangerous if you don't close the distance.

const FIRE_RATE := 0.15  # Seconds between shots
const FIREBALL_SPEED := 220.0
const FIREBALL_DAMAGE := 1
const FIREBALL_LIFETIME := 2.0

var fire_timer := 0.0
var _is_firing := false


func _ready() -> void:
	super._ready()
	health = 3
	damage = 1
	move_speed = 0.0  # Doesn't move — turret style
	detection_range = 180.0
	attack_range = 180.0
	xp_reward = GameConfig.FIREBALL_GUNNER_XP
	cash_reward = GameConfig.FIREBALL_GUNNER_CASH
	current_health = health
	attack_cooldown = FIRE_RATE
	self.modulate = Color(1.0, 0.3, 0.1)


func _ai_behavior(delta: float) -> void:
	velocity.x = 0.0
	
	var player := _find_player()
	if not player:
		_is_firing = false
		return
	
	var dist := global_position.distance_to(player.global_position)
	if dist <= detection_range:
		_is_firing = true
		fire_timer += delta
		if fire_timer >= FIRE_RATE:
			fire_timer = 0.0
			_fire_at_player(player)
	else:
		_is_firing = false


func _fire_at_player(player: Node2D) -> void:
	## Shoot a fast fireball directly at the player's current position.
	var fireball := Area2D.new()
	fireball.name = "Fireball"
	var scene_root := get_tree().current_scene
	if not scene_root:
		fireball.queue_free()
		return
	scene_root.add_child(fireball)
	fireball.global_position = global_position + Vector2(0, -10)

	# Collision
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 3.0
	col.shape = shape
	fireball.add_child(col)

	# Fireball sprite — bright orange/yellow
	var spr := Sprite2D.new()
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	# Core (bright yellow)
	for x in range(1, 5):
		for y in range(1, 5):
			img.set_pixel(x, y, Color(1.0, 0.9, 0.2))
	# Outer glow (orange)
	for x in range(6):
		img.set_pixel(x, 0, Color(1.0, 0.4, 0.0, 0.7))
		img.set_pixel(x, 5, Color(1.0, 0.4, 0.0, 0.7))
	for y in range(6):
		img.set_pixel(0, y, Color(1.0, 0.4, 0.0, 0.7))
		img.set_pixel(5, y, Color(1.0, 0.4, 0.0, 0.7))
	spr.texture = ImageTexture.create_from_image(img)
	fireball.add_child(spr)

	fireball.collision_layer = 2
	fireball.collision_mask = 1 | 16

	# Direction toward player
	var dir := (player.global_position - global_position).normalized()

	# Damage on contact with player
	fireball.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			body.apply_hit(FIREBALL_DAMAGE, dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 4.0)
			fireball.queue_free()
	)

	# Damage on contact with rescue NPC
	fireball.area_entered.connect(func(area: Area2D):
		var parent_node := area.get_parent()
		if parent_node and parent_node.has_method("take_damage"):
			parent_node.take_damage(FIREBALL_DAMAGE)
			fireball.queue_free()
	)

	# Movement via tween
	var end_pos := global_position + dir * FIREBALL_SPEED * FIREBALL_LIFETIME
	var tween := fireball.create_tween()
	tween.tween_property(fireball, "global_position", end_pos, FIREBALL_LIFETIME)
	tween.tween_callback(fireball.queue_free)
