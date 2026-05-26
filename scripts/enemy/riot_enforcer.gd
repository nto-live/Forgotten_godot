class_name RiotEnforcer
extends EnemyBase
## Armored enemy with a frontal shield. Slow but tanky.
## Shield blocks frontal attacks (2 hits to break, regenerates after 1.5s).
## Vulnerable from behind or above.
## Lobs flaming bags at the player from range.

const SHIELD_MAX_HITS := 2
const SHIELD_REGEN_TIME := 1.5
const LOB_COOLDOWN := 2.5
const LOB_RANGE := 120.0
const BAG_SPEED := 100.0
const BAG_GRAVITY := 280.0

var shield_hits := 0
var shield_active := true
var shield_regen_timer := 0.0
var lob_timer := 0.0


func _ready() -> void:
	super._ready()
	health = 5
	damage = 2
	move_speed = 24.0
	xp_reward = GameConfig.RIOT_ENFORCER_XP
	cash_reward = GameConfig.RIOT_ENFORCER_CASH
	current_health = health
	attack_cooldown = 1.2
	self.modulate = Color(0.4, 0.5, 1.0)


func _ai_behavior(delta: float) -> void:
	# Shield regeneration
	if not shield_active:
		shield_regen_timer += delta
		if shield_regen_timer >= SHIELD_REGEN_TIME:
			shield_active = true
			shield_hits = 0
			shield_regen_timer = 0.0

	lob_timer += delta

	var player := _find_player()
	if not player:
		_idle_patrol(delta)
		return

	var dist := global_position.distance_to(player.global_position)

	if dist <= attack_range:
		velocity.x = 0.0
		_attack_player(player)
	elif dist <= LOB_RANGE and lob_timer >= LOB_COOLDOWN:
		# In lob range — throw a burst of 3 flaming bags
		velocity.x = 0.0
		_lob_burst(player)
		lob_timer = 0.0
	elif dist <= detection_range:
		_move_toward_player(player)
	else:
		_idle_patrol(delta)


func _lob_burst(player: Node2D) -> void:
	## Lob 3 flaming bags in quick succession (0.1s apart).
	_lob_bag(player)
	get_tree().create_timer(0.1).timeout.connect(func():
		if is_instance_valid(self) and not is_dead:
			_lob_bag(player)
	)
	get_tree().create_timer(0.2).timeout.connect(func():
		if is_instance_valid(self) and not is_dead:
			_lob_bag(player)
	)


func _lob_bag(player: Node2D) -> void:
	## Lob a flaming bag in an arc toward the player.
	var bag := Area2D.new()
	bag.name = "LobBag"
	var scene_root := get_tree().current_scene
	if not scene_root:
		return
	scene_root.add_child(bag)
	bag.global_position = global_position + Vector2(0, -12)

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, 8)
	col.shape = shape
	bag.add_child(col)

	# Flaming bag sprite
	var spr := Sprite2D.new()
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.8, 0.35, 0.05))
	for x in range(2, 6):
		img.set_pixel(x, 0, Color(1.0, 0.7, 0.1))
		img.set_pixel(x, 1, Color(1.0, 0.4, 0.0))
	spr.texture = ImageTexture.create_from_image(img)
	bag.add_child(spr)

	bag.collision_layer = 2
	bag.collision_mask = 1 | 16

	# Calculate arc velocity toward player
	var dir_x: float = sign(player.global_position.x - global_position.x)
	var dist_x := absf(player.global_position.x - global_position.x)
	var vel_x := dir_x * clampf(dist_x * 0.8, 40.0, BAG_SPEED)
	var vel_y := -120.0  # Upward arc

	var bag_damage := damage
	var bag_vel := Vector2(vel_x, vel_y)

	# Movement script
	var fall_node := Node.new()
	fall_node.name = "ArcLogic"
	fall_node.set_script(_get_arc_script())
	fall_node.set_meta("vel", bag_vel)
	bag.add_child(fall_node)

	# Damage on contact with player
	bag.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			body.apply_hit(bag_damage, Vector2(dir_x, -0.5).normalized() * GameConfig.ENEMY_KNOCKBACK_FORCE * 4.0)
			bag.queue_free()
	)

	# Damage on contact with rescue NPC
	bag.area_entered.connect(func(area: Area2D):
		var parent_node := area.get_parent()
		if parent_node and parent_node.has_method("take_damage"):
			parent_node.take_damage(bag_damage)
			bag.queue_free()
	)

	# Destroy after timeout
	get_tree().create_timer(3.0).timeout.connect(func():
		if is_instance_valid(bag):
			bag.queue_free()
	)


static var _arc_script_cache: GDScript = null

static func _get_arc_script() -> GDScript:
	if _arc_script_cache:
		return _arc_script_cache
	_arc_script_cache = GDScript.new()
	_arc_script_cache.source_code = """extends Node

var vel := Vector2.ZERO
const GRAVITY := 280.0

func _ready() -> void:
	vel = get_meta("vel")

func _process(delta: float) -> void:
	vel.y += GRAVITY * delta
	var bag = get_parent()
	if is_instance_valid(bag):
		bag.position += vel * delta
		if bag.position.y > 300.0:
			bag.queue_free()
	else:
		queue_free()
"""
	_arc_script_cache.reload()
	return _arc_script_cache


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return

	# Determine if attack is from the front
	var is_frontal := _is_frontal_hit(knockback)

	if shield_active and is_frontal:
		# Shield absorbs the hit
		shield_hits += 1
		AudioManager.play_sfx("hit")
		if shield_hits >= SHIELD_MAX_HITS:
			shield_active = false
			shield_regen_timer = 0.0
		# No knockback while shield is up
		return

	# Shield is down or hit from behind/above — take full damage
	current_health -= damage_amount

	if knockback != Vector2.ZERO and not shield_active:
		velocity = knockback

	AudioManager.play_sfx("hit")

	if current_health <= 0:
		die()


func _is_frontal_hit(knockback: Vector2) -> bool:
	if knockback == Vector2.ZERO:
		return true
	# If knockback pushes us in the direction we're facing, it came from the front
	var facing_dir := -1.0 if sprite and sprite.flip_h else 1.0
	# Knockback direction is away from attacker, so if it matches our facing, attack was frontal
	return sign(knockback.x) == sign(facing_dir) or knockback.y > 10.0
