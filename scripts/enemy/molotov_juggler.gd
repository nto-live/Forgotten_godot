class_name MolotovJuggler
extends EnemyBase
## Ranged enemy that juggles molotov cocktails and throws them in arcs.
## Stands still juggling, throws 3 molotovs when player is in range, then flees.
## Molotovs leave fire patches that damage the player for 3 seconds.

enum State { JUGGLING, THROWING, FLEEING }

const THROW_ARC_HEIGHT := 60.0
const THROW_SPEED := 0.6  # Seconds per throw arc
const THROW_INTERVAL := 0.15  # Delay between successive throws
const FLEE_DURATION := 2.0
const FIRE_PATCH_DURATION := 3.0
const FIRE_PATCH_DAMAGE := 1
const JUGGLE_BOB_SPEED := 8.0
const JUGGLE_RADIUS := 6.0

var state := State.JUGGLING
var state_timer := 0.0
var _throws_remaining := 0
var _throw_delay_timer := 0.0
var _flee_direction := 1.0

# Juggle visual
var _juggle_sprites: Array[Sprite2D] = []
var _juggle_time := 0.0


func _ready() -> void:
	super._ready()
	health = 2
	damage = 1
	move_speed = 60.0
	detection_range = 120.0
	attack_range = 120.0
	xp_reward = GameConfig.MOLOTOV_JUGGLER_XP
	cash_reward = GameConfig.MOLOTOV_JUGGLER_CASH
	current_health = health
	attack_cooldown = 3.0
	self.modulate = Color(1.0, 0.7, 0.2)
	_create_juggle_visuals()


func _create_juggle_visuals() -> void:
	## Create 3 small molotov sprites that orbit above the enemy head.
	for i in 3:
		var mol := Sprite2D.new()
		var img := Image.create(4, 6, false, Image.FORMAT_RGBA8)
		# Bottle body (dark green)
		for y in range(2, 6):
			for x in range(1, 3):
				img.set_pixel(x, y, Color(0.2, 0.5, 0.1))
		# Rag/flame on top (orange)
		img.set_pixel(1, 0, Color(1.0, 0.6, 0.0))
		img.set_pixel(2, 0, Color(1.0, 0.8, 0.1))
		img.set_pixel(1, 1, Color(1.0, 0.4, 0.0))
		img.set_pixel(2, 1, Color(0.9, 0.3, 0.0))
		mol.texture = ImageTexture.create_from_image(img)
		mol.z_index = 14
		add_child(mol)
		_juggle_sprites.append(mol)


func _ai_behavior(delta: float) -> void:
	match state:
		State.JUGGLING:
			velocity.x = 0.0
			_juggle_time += delta
			_update_juggle_visuals()

			var player := _find_player()
			if player:
				var dist := global_position.distance_to(player.global_position)
				if dist <= detection_range and time_since_last_attack >= attack_cooldown:
					_start_throwing(player)

		State.THROWING:
			velocity.x = 0.0
			_throw_delay_timer -= delta
			if _throw_delay_timer <= 0.0 and _throws_remaining > 0:
				var player := _find_player()
				if player:
					_throw_molotov(player.global_position)
				_throws_remaining -= 1
				_throw_delay_timer = THROW_INTERVAL
			if _throws_remaining <= 0 and _throw_delay_timer <= 0.0:
				_start_fleeing()

		State.FLEEING:
			state_timer -= delta
			velocity.x = _flee_direction * move_speed
			if state_timer <= 0.0:
				state = State.JUGGLING
				time_since_last_attack = 0.0
				_show_juggle_visuals(true)


func _start_throwing(player: Node2D) -> void:
	state = State.THROWING
	_throws_remaining = 3
	_throw_delay_timer = 0.0
	time_since_last_attack = 0.0
	_show_juggle_visuals(false)


func _start_fleeing() -> void:
	state = State.FLEEING
	state_timer = FLEE_DURATION
	var player := _find_player()
	if player:
		_flee_direction = sign(global_position.x - player.global_position.x)
	else:
		_flee_direction = 1.0 if randf() > 0.5 else -1.0
	if _flee_direction == 0.0:
		_flee_direction = 1.0


func _throw_molotov(target_pos: Vector2) -> void:
	## Throw a molotov in a high arc toward the target position.
	var molotov := Area2D.new()
	molotov.name = "Molotov"
	var scene_root := get_tree().current_scene
	if not scene_root:
		molotov.queue_free()
		return
	scene_root.add_child(molotov)
	molotov.global_position = global_position + Vector2(0, -20)

	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 3.0
	col.shape = shape
	molotov.add_child(col)

	# Molotov sprite
	var spr := Sprite2D.new()
	var img := Image.create(4, 6, false, Image.FORMAT_RGBA8)
	for y in range(2, 6):
		for x in range(1, 3):
			img.set_pixel(x, y, Color(0.2, 0.5, 0.1))
	img.set_pixel(1, 0, Color(1.0, 0.6, 0.0))
	img.set_pixel(2, 0, Color(1.0, 0.8, 0.1))
	img.set_pixel(1, 1, Color(1.0, 0.4, 0.0))
	img.set_pixel(2, 1, Color(0.9, 0.3, 0.0))
	spr.texture = ImageTexture.create_from_image(img)
	molotov.add_child(spr)

	molotov.collision_layer = 2
	molotov.collision_mask = 1 | 16

	var start_pos := molotov.global_position
	var end_pos := target_pos
	var mid_y := minf(start_pos.y, end_pos.y) - THROW_ARC_HEIGHT

	# Animate the arc using a tween
	var tween := molotov.create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_method(func(t: float):
		if not is_instance_valid(molotov):
			return
		var x_pos := lerpf(start_pos.x, end_pos.x, t)
		# Parabolic Y: lerp between start->mid->end
		var y_pos: float
		if t < 0.5:
			y_pos = lerpf(start_pos.y, mid_y, t * 2.0)
		else:
			y_pos = lerpf(mid_y, end_pos.y, (t - 0.5) * 2.0)
		molotov.global_position = Vector2(x_pos, y_pos)
	, 0.0, 1.0, THROW_SPEED)
	tween.tween_callback(func():
		if is_instance_valid(molotov):
			_spawn_fire_patch(molotov.global_position)
			molotov.queue_free()
	)

	# If it hits the player mid-air, deal damage and explode
	var mol_damage := damage
	molotov.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit"):
			var kb_dir := (body.global_position - global_position).normalized()
			body.apply_hit(mol_damage, kb_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 4.0)
			_spawn_fire_patch(molotov.global_position)
			molotov.queue_free()
	)

	molotov.area_entered.connect(func(area: Area2D):
		var parent_node := area.get_parent()
		if parent_node and parent_node.has_method("take_damage"):
			parent_node.take_damage(mol_damage)
			_spawn_fire_patch(molotov.global_position)
			molotov.queue_free()
	)


func _spawn_fire_patch(pos: Vector2) -> void:
	## Create a fire patch on the ground that damages the player for FIRE_PATCH_DURATION seconds.
	var patch := Area2D.new()
	patch.name = "FirePatch"
	var scene_root := get_tree().current_scene
	if not scene_root:
		patch.queue_free()
		return
	scene_root.add_child(patch)
	patch.global_position = pos

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16, 6)
	col.shape = shape
	patch.add_child(col)

	# Fire patch sprite (flickering orange/red)
	var spr := Sprite2D.new()
	var img := Image.create(16, 6, false, Image.FORMAT_RGBA8)
	for y in range(6):
		for x in range(16):
			var intensity := randf_range(0.6, 1.0)
			img.set_pixel(x, y, Color(intensity, intensity * 0.4, 0.0, 0.8))
	spr.texture = ImageTexture.create_from_image(img)
	patch.add_child(spr)

	patch.collision_layer = 2
	patch.collision_mask = 1 | 16

	# Damage tick tracking
	var damage_cooldown := {"timer": 0.0}

	patch.body_entered.connect(func(body: Node2D):
		if body.has_method("apply_hit") and damage_cooldown["timer"] <= 0.0:
			body.apply_hit(FIRE_PATCH_DAMAGE, Vector2.ZERO)
			AudioManager.play_sfx("hit")
			damage_cooldown["timer"] = 0.5
	)

	patch.area_entered.connect(func(area: Area2D):
		var parent_node := area.get_parent()
		if parent_node and parent_node.has_method("take_damage"):
			parent_node.take_damage(FIRE_PATCH_DAMAGE)
	)

	# Destroy after duration
	get_tree().create_timer(FIRE_PATCH_DURATION).timeout.connect(func():
		if is_instance_valid(patch):
			patch.queue_free()
	)


func _update_juggle_visuals() -> void:
	## Animate the 3 molotov sprites in a circular pattern above the enemy.
	for i in _juggle_sprites.size():
		var angle := _juggle_time * JUGGLE_BOB_SPEED + (i * TAU / 3.0)
		var offset_x := cos(angle) * JUGGLE_RADIUS
		var offset_y := sin(angle) * (JUGGLE_RADIUS * 0.4) - 28.0
		_juggle_sprites[i].position = Vector2(offset_x, offset_y)


func _show_juggle_visuals(show: bool) -> void:
	for mol in _juggle_sprites:
		mol.visible = show
