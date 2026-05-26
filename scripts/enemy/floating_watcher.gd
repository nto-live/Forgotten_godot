class_name FloatingWatcher
extends EnemyBase
## Flying enemy that swoops randomly across the screen dropping brown bags on Charlie.
## Ignores gravity. Flies in random directions, periodically dropping damaging bags
## that fall straight down. Can be hit by ranged attacks or when it dips low enough.

const FLY_SPEED := 70.0
var FLY_HEIGHT_MIN := 20.0
var FLY_HEIGHT_MAX := 120.0
const DROP_INTERVAL := 1.8
const BAG_FALL_SPEED := 140.0
const BAG_GRAVITY := 320.0
const DIRECTION_CHANGE_INTERVAL := 2.0

var drop_timer := 0.0
var direction_timer := 0.0
var fly_direction := Vector2.ZERO
var _level_width := 800.0  # Updated on ready based on level
var _is_burst_variant := false  # If true, fires projectiles in all directions instead of dropping bags


func _ready() -> void:
	super._ready()
	health = 3
	damage = 1
	move_speed = FLY_SPEED
	xp_reward = GameConfig.FLOATING_WATCHER_XP
	cash_reward = GameConfig.FLOATING_WATCHER_CASH
	current_health = health
	attack_range = 999.0  # Drops bags from anywhere
	detection_range = 999.0
	
	# Flying enemy — don't collide with ground/platforms
	collision_mask = 0
	
	# Distinct green tint so it's visually different from other enemies
	self.modulate = Color(0.3, 1.0, 0.4)
	
	# Estimate level width from boundaries or generator
	var generator = get_parent()
	if generator and "level_width" in generator:
		_level_width = float(generator.level_width) * 16.0
	elif generator and "ARENA_WIDTH" in generator:
		_level_width = float(generator.ARENA_WIDTH)
	else:
		# Check scene root for ARENA_WIDTH (bandit encounter)
		var scene_root = get_tree().current_scene
		if scene_root and "ARENA_WIDTH" in scene_root:
			_level_width = float(scene_root.ARENA_WIDTH)
		else:
			_level_width = 320.0  # Safe default for small arenas
	
	# Start with a random fly direction
	_pick_new_direction()
	# Double-check we have movement
	if fly_direction.length() < 0.1:
		fly_direction = Vector2(1.0, -0.2).normalized()
	
	# Height band is set dynamically relative to the player each frame
	# Start within the flight band
	global_position.y = FLY_HEIGHT_MIN + randf() * (FLY_HEIGHT_MAX - FLY_HEIGHT_MIN)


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
	else:
		_ai_behavior(delta)

	# Move directly — no move_and_slide needed for a flying enemy with no collisions
	global_position += fly_direction * FLY_SPEED * delta
	_update_sprite_direction()


func _ai_behavior(delta: float) -> void:
	drop_timer += delta
	direction_timer += delta
	
	# Change direction periodically
	if direction_timer >= DIRECTION_CHANGE_INTERVAL:
		direction_timer = 0.0
		_pick_new_direction()
	
	# Fly in the current direction
	velocity = fly_direction * FLY_SPEED
	
	# Keep within level bounds vertically
	if global_position.y < FLY_HEIGHT_MIN:
		fly_direction.y = absf(fly_direction.y)
	elif global_position.y > FLY_HEIGHT_MAX:
		fly_direction.y = -absf(fly_direction.y)
	
	# Wrap horizontally or bounce off edges
	if global_position.x < 16.0:
		fly_direction.x = absf(fly_direction.x)
	elif global_position.x > _level_width - 16.0:
		fly_direction.x = -absf(fly_direction.x)
	
	# Drop a bag on the player
	if drop_timer >= DROP_INTERVAL:
		drop_timer = 0.0
		if _is_burst_variant:
			_fire_burst()
		else:
			_drop_bag()


func _pick_new_direction() -> void:
	## Pick a random flight direction with bias toward the player or rescue NPC.
	var target: Node2D = null
	
	# 40% chance to target the rescue NPC if one exists
	if randf() < 0.4:
		var npcs := get_tree().get_nodes_in_group("rescue_npc")
		if npcs.size() > 0 and is_instance_valid(npcs[0]):
			target = npcs[0] as Node2D
	
	# Otherwise target the player
	if not target:
		target = _find_player()
	
	if target:
		var dir_to_target: float = sign(target.global_position.x - global_position.x)
		if dir_to_target == 0:
			dir_to_target = 1.0
		fly_direction.x = dir_to_target * randf_range(0.5, 1.0)
	else:
		fly_direction.x = 1.0 if randf() > 0.5 else -1.0
	
	fly_direction.y = randf_range(-0.3, 0.3)
	fly_direction = fly_direction.normalized()
	# Safety: ensure we always have movement
	if fly_direction.length() < 0.1:
		fly_direction = Vector2(1.0, 0.0)


func _drop_bag() -> void:
	## Drop a flaming bag that falls straight down and damages the player on contact.
	var bag := Area2D.new()
	bag.name = "FlamingBag"
	get_tree().current_scene.add_child(bag)
	bag.global_position = global_position
	
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, 10)
	col.shape = shape
	bag.add_child(col)
	
	# Flaming bag sprite (orange/red with fire top)
	var spr := Sprite2D.new()
	var img := Image.create(8, 10, false, Image.FORMAT_RGBA8)
	# Bag body (dark orange)
	img.fill(Color(0.7, 0.3, 0.05))
	# Flames on top (bright orange/yellow)
	for x in range(1, 7):
		img.set_pixel(x, 0, Color(1.0, 0.8, 0.1))
		img.set_pixel(x, 1, Color(1.0, 0.5, 0.0))
	img.set_pixel(3, 0, Color(1.0, 1.0, 0.3))
	img.set_pixel(4, 0, Color(1.0, 1.0, 0.3))
	# Charred bottom
	for x in range(1, 7):
		img.set_pixel(x, 9, Color(0.2, 0.1, 0.05))
		img.set_pixel(x, 8, Color(0.4, 0.15, 0.05))
	spr.texture = ImageTexture.create_from_image(img)
	bag.add_child(spr)
	
	bag.collision_layer = 2  # Enemy layer
	bag.collision_mask = 1 | 16   # Detect player (1) and rescue NPC hitbox (16)
	
	var bag_damage := damage
	var bag_speed := 0.0
	
	# Animate the bag falling with gravity
	bag.set_meta("fall_speed", bag_speed)
	bag.set_process(true)
	
	# Use a script-like approach via a timer + process
	var fall_script := Node.new()
	fall_script.name = "FallLogic"
	fall_script.set_script(_get_bag_fall_script())
	fall_script.set_meta("bag", bag)
	fall_script.set_meta("speed", 0.0)
	bag.add_child(fall_script)
	
	# Damage on contact with player
	bag.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			body.apply_hit(bag_damage, Vector2(0, 1) * GameConfig.ENEMY_KNOCKBACK_FORCE * 4.0)
			bag.queue_free()
	)
	
	# Damage on contact with rescue NPC hitbox
	bag.area_entered.connect(func(area: Area2D):
		var parent_node := area.get_parent()
		if parent_node and parent_node.has_method("take_damage"):
			parent_node.take_damage(bag_damage)
			bag.queue_free()
	)
	
	# Destroy bag after it falls off screen
	get_tree().create_timer(3.0).timeout.connect(func():
		if is_instance_valid(bag):
			bag.queue_free()
	)


func _fire_burst() -> void:
	## Fire projectiles in 8 directions at once.
	var directions := [
		Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1),
		Vector2(1, 1).normalized(), Vector2(-1, 1).normalized(),
		Vector2(1, -1).normalized(), Vector2(-1, -1).normalized(),
	]
	for dir in directions:
		var proj := Area2D.new()
		proj.name = "BurstProjectile"
		get_tree().current_scene.add_child(proj)
		proj.global_position = global_position

		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 3.0
		col.shape = shape
		proj.add_child(col)

		# Small orange fireball
		var spr := Sprite2D.new()
		var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
		img.fill(Color(1.0, 0.4, 0.0))
		img.set_pixel(2, 2, Color(1.0, 1.0, 0.3))
		img.set_pixel(3, 2, Color(1.0, 1.0, 0.3))
		img.set_pixel(2, 3, Color(1.0, 1.0, 0.3))
		img.set_pixel(3, 3, Color(1.0, 1.0, 0.3))
		spr.texture = ImageTexture.create_from_image(img)
		proj.add_child(spr)

		proj.collision_layer = 2
		proj.collision_mask = 1 | 16  # Detect player (1) and rescue NPC hitbox (16)

		var proj_damage := damage
		var proj_dir := dir
		proj.body_entered.connect(func(body: Node2D):
			if body.has_method("apply_hit"):
				body.apply_hit(proj_damage, proj_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 4.0)
				proj.queue_free()
		)

		# Damage rescue NPC on contact
		proj.area_entered.connect(func(area: Area2D):
			var parent_node := area.get_parent()
			if parent_node and parent_node.has_method("take_damage"):
				parent_node.take_damage(proj_damage)
				proj.queue_free()
		)

		# Movement
		var speed := 90.0
		var tween := proj.create_tween()
		var end_pos := global_position + dir * 200.0
		tween.tween_property(proj, "global_position", end_pos, 200.0 / speed)
		tween.tween_callback(proj.queue_free)


## Returns a simple GDScript that makes the bag fall with gravity.
static var _bag_script: GDScript = null

static func _get_bag_fall_script() -> GDScript:
	if _bag_script:
		return _bag_script
	_bag_script = GDScript.new()
	_bag_script.source_code = """extends Node

var fall_speed := 0.0
const GRAVITY := 320.0

func _process(delta: float) -> void:
	fall_speed += GRAVITY * delta
	var bag = get_parent()
	if is_instance_valid(bag):
		bag.position.y += fall_speed * delta
	else:
		queue_free()
"""
	_bag_script.reload()
	return _bag_script


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	super.take_damage(damage_amount, knockback)
