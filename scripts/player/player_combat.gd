class_name PlayerCombat
extends Node2D
## Handles all of Charlie's attack types:
## melee (standing/crouching/aerial), ranged, and voice attacks.
## Melee stats come from the equipped weapon via WeaponRegistry.

@export var melee_range := 28.0
@export var melee_damage := 2
@export var melee_attack_duration := 0.2
@export var melee_knockback_force := 100.0

@export var projectile_speed := 192.0
@export var projectile_scene: PackedScene

@export var voice_sonic_cry_range := 48.0
@export var voice_sonic_cry_damage := 3
@export var voice_sonic_cry_force := 128.0
@export var voice_sonic_cry_cooldown := 15.0

@export var voice_operatic_scream_range := 32.0
@export var voice_operatic_scream_damage := 1
@export var voice_operatic_scream_stun := 0.5
@export var voice_operatic_scream_cooldown := 8.0

@export var voice_attack_duration := 0.5

@onready var player: PlayerSideScroller = get_parent()
@onready var melee_hitbox: Area2D = $MeleeHitbox
@onready var fire_point: Marker2D = $FirePoint

var attack_cooldown := 0.0
var sonic_cry_cooldown_timer := 0.0
var operatic_scream_cooldown_timer := 0.0
var damage_bonus := 0

## Currently equipped weapon
var equipped_weapon_id := "fists"


func _ready() -> void:
	if GameManager.player_stats and "equipped_weapon" in GameManager.player_stats:
		equip_weapon(GameManager.player_stats.equipped_weapon)


func _process(delta: float) -> void:
	if attack_cooldown > 0:
		attack_cooldown -= delta
	if sonic_cry_cooldown_timer > 0:
		sonic_cry_cooldown_timer -= delta
	if operatic_scream_cooldown_timer > 0:
		operatic_scream_cooldown_timer -= delta


func get_weapon() -> WeaponData:
	return WeaponRegistry.get_weapon(equipped_weapon_id)


func equip_weapon(weapon_id: String) -> void:
	## Equip a weapon by ID. Updates melee stats from the weapon data.
	equipped_weapon_id = weapon_id
	var w := get_weapon()
	melee_damage = w.damage
	melee_knockback_force = w.knockback_force
	melee_attack_duration = w.attack_speed
	melee_range = 28.0 + w.range_bonus
	print("[Combat] Equipped: %s (DMG:%d KB:%.0f SPD:%.2f RNG:%.0f)" % [w.weapon_name, w.damage, w.knockback_force, w.attack_speed, melee_range])


func attack_melee() -> void:
	if attack_cooldown > 0:
		return
	
	# Up-thrust works both grounded and airborne
	if Input.is_action_pressed("move_up"):
		_attack_up_thrust()
		return
	
	# Down-thrust only while airborne
	if not player.is_on_floor() and Input.is_action_pressed("move_down"):
		_attack_down_thrust()
		return
	
	player.set_attacking(true)
	attack_cooldown = melee_attack_duration
	AudioManager.play_sfx("attack")
	
	# Visual slash effect (colored by weapon)
	var w := get_weapon()
	var effective_range := melee_range * w.reach_multiplier
	_show_melee_flash_colored(effective_range, w.color)
	
	# Detect enemies in melee range
	var enemies := _get_enemies_in_range(effective_range)
	for enemy in enemies:
		var knockback: Vector2 = (enemy.global_position - global_position).normalized()
		var total_damage := melee_damage + damage_bonus
		
		# Crit check
		if w.crit_chance > 0.0 and randf() < w.crit_chance:
			total_damage *= 2
		
		# Armor pierce — bypass shield
		if w.armor_pierce and enemy.has_method("take_damage"):
			# Force damage through by temporarily disabling shield
			if "shield_active" in enemy:
				var old_shield = enemy.shield_active
				enemy.shield_active = false
				enemy.take_damage(total_damage, knockback * melee_knockback_force)
				enemy.shield_active = old_shield
			else:
				enemy.take_damage(total_damage, knockback * melee_knockback_force)
		else:
			enemy.take_damage(total_damage, knockback * melee_knockback_force)
		
		# Stun
		if w.stun_duration > 0.0 and enemy.has_method("set_stunned"):
			enemy.set_stunned(w.stun_duration)
		
		# Fire damage (tick over 2 seconds)
		if w.fire_damage > 0 and is_instance_valid(enemy):
			_apply_fire_dot(enemy, w.fire_damage)
	
	# Lifesteal — check if any enemy died
	if w.lifesteal and enemies.size() > 0:
		for enemy in enemies:
			if not is_instance_valid(enemy) or ("is_dead" in enemy and enemy.is_dead):
				if GameManager.player_stats:
					GameManager.player_stats.heal(1)
				break
	
	if enemies.size() > 0:
		RumbleManager.rumble_melee_hit()
	
	await get_tree().create_timer(melee_attack_duration).timeout
	player.set_attacking(false)


func _attack_up_thrust() -> void:
	## Thrust weapon upward while airborne — hits enemies above.
	player.set_attacking(true)
	attack_cooldown = melee_attack_duration
	AudioManager.play_sfx("attack")
	
	# Visual: upward slash
	var flash := Sprite2D.new()
	var img := Image.create(12, int(melee_range), false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0, 0.8))
	flash.texture = ImageTexture.create_from_image(img)
	flash.z_index = 10
	flash.position = Vector2(0, -melee_range * 0.5 - 12.0)
	player.add_child(flash)
	get_tree().create_timer(0.1).timeout.connect(func():
		if is_instance_valid(flash):
			flash.queue_free()
	)
	
	# Hit enemies above the player
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy_node in enemies:
		if not is_instance_valid(enemy_node) or not enemy_node is Node2D:
			continue
		var enemy := enemy_node as Node2D
		var diff := enemy.global_position - player.global_position
		# Check if enemy is above and within range
		if diff.y < 0 and diff.y > -melee_range and absf(diff.x) < 16.0:
			if enemy.has_method("take_damage"):
				var total_damage := melee_damage + damage_bonus
				enemy.take_damage(total_damage, Vector2(0, -melee_knockback_force))
	
	# Small upward boost on hit
	if player.velocity.y > -50.0:
		player.velocity.y = -50.0
	
	RumbleManager.rumble_melee_hit()
	await get_tree().create_timer(melee_attack_duration).timeout
	player.set_attacking(false)


func _attack_down_thrust() -> void:
	## Thrust weapon downward while airborne — hits enemies below, bounces player up.
	player.set_attacking(true)
	attack_cooldown = melee_attack_duration
	AudioManager.play_sfx("attack")
	
	# Visual: downward slash
	var flash := Sprite2D.new()
	var img := Image.create(12, int(melee_range), false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 0.8, 0.3, 0.8))
	flash.texture = ImageTexture.create_from_image(img)
	flash.z_index = 10
	flash.position = Vector2(0, melee_range * 0.5)
	player.add_child(flash)
	get_tree().create_timer(0.1).timeout.connect(func():
		if is_instance_valid(flash):
			flash.queue_free()
	)
	
	# Hit enemies below the player
	var hit_something := false
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy_node in enemies:
		if not is_instance_valid(enemy_node) or not enemy_node is Node2D:
			continue
		var enemy := enemy_node as Node2D
		var diff := enemy.global_position - player.global_position
		# Horizontal tolerance: wider for bosses (64px sprites) vs normal enemies (32px)
		var x_tolerance := 32.0 if enemy is BossEnemy else 16.0
		# Check if enemy is below and within range
		if diff.y > 0 and diff.y < melee_range + 16.0 and absf(diff.x) < x_tolerance:
			if enemy.has_method("take_damage"):
				var total_damage := melee_damage + damage_bonus
				enemy.take_damage(total_damage, Vector2(0, melee_knockback_force))
				hit_something = true
	
	# Bounce player upward on hit (pogo stick style)
	if hit_something:
		player.velocity.y = -180.0
		RumbleManager.rumble_melee_hit()
	
	await get_tree().create_timer(melee_attack_duration).timeout
	player.set_attacking(false)


func attack_ranged() -> void:
	print("[Ranged] attack_ranged() called. cooldown=%.2f ammo=%s" % [attack_cooldown, str(player.stats.ammo) if player.stats else "NO_STATS"])
	if attack_cooldown > 0:
		print("[Ranged] BLOCKED by cooldown (%.2f remaining)" % attack_cooldown)
		return
	if not player.stats.has_ammo():
		print("[Ranged] BLOCKED - no ammo")
		return
	
	player.stats.use_ammo(1)
	player.set_attacking(true)
	attack_cooldown = 0.25
	AudioManager.play_sfx("attack")
	RumbleManager.rumble_ranged_fire()
	
	# Determine shoot direction: up, down, or horizontal
	var dir: Vector2
	var spawn_pos: Vector2
	if Input.is_action_pressed("move_up"):
		dir = Vector2.UP
		spawn_pos = global_position + Vector2(0, -20.0)
	elif Input.is_action_pressed("move_down"):
		dir = Vector2.DOWN
		spawn_pos = global_position + Vector2(0, 4.0)
	else:
		dir = Vector2.RIGHT if player.facing_right else Vector2.LEFT
		spawn_pos = global_position + Vector2(8.0 if player.facing_right else -8.0, -12.0)
	
	print("[Ranged] Firing dir=%s pos=%s projectile_scene=%s fire_point=%s" % [str(dir), str(spawn_pos), str(projectile_scene != null), str(fire_point != null)])
	
	if projectile_scene and fire_point:
		var proj := projectile_scene.instantiate() as Node2D
		get_tree().current_scene.add_child(proj)
		proj.global_position = spawn_pos
		if proj.has_method("setup"):
			proj.setup(dir, projectile_speed, GameConfig.RANGED_DAMAGE + damage_bonus)
		print("[Ranged] Spawned scene projectile at %s" % str(spawn_pos))
	else:
		# Create projectile programmatically
		_spawn_projectile(spawn_pos, dir, projectile_speed, GameConfig.RANGED_DAMAGE + damage_bonus)
		print("[Ranged] Spawned programmatic projectile at %s" % str(spawn_pos))
	
	await get_tree().create_timer(0.25).timeout
	player.set_attacking(false)


func _spawn_projectile(pos: Vector2, dir: Vector2, speed: float, dmg: int) -> void:
	var proj := Area2D.new()
	proj.name = "Projectile"
	proj.global_position = pos
	proj.collision_layer = 64  # Projectile layer
	proj.collision_mask = 2    # Hit enemies
	
	# Sprite (small yellow bullet — rotated for vertical shots)
	var sprite := Sprite2D.new()
	var img := Image.create(6, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 0.9, 0.2))
	# Bright tip
	for y in range(4):
		img.set_pixel(5, y, Color(1.0, 1.0, 0.8))
	sprite.texture = ImageTexture.create_from_image(img)
	if dir == Vector2.UP:
		sprite.rotation = -PI / 2.0
	elif dir == Vector2.DOWN:
		sprite.rotation = PI / 2.0
	proj.add_child(sprite)
	
	# Collision
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	if dir == Vector2.UP or dir == Vector2.DOWN:
		shape.size = Vector2(4, 6)  # Swap dimensions for vertical
	else:
		shape.size = Vector2(6, 4)
	col.shape = shape
	proj.add_child(col)
	
	# Set the movement script BEFORE adding to tree and connecting signals
	proj.set_script(_create_projectile_script(dir, speed))
	
	get_tree().current_scene.add_child(proj)
	
	# Connect hit detection AFTER script is set so it doesn't get disconnected
	proj.body_entered.connect(func(body: Node2D):
		print("[ProjHit] body_entered: %s (is EnemyBase: %s)" % [body.name, str(body is EnemyBase)])
		if body is EnemyBase:
			var kb: Vector2 = dir * 48.0
			body.take_damage(dmg, kb)
			proj.queue_free()
	)


func attack_voice_sonic_cry() -> void:
	if sonic_cry_cooldown_timer > 0 or attack_cooldown > 0:
		return
	
	player.set_attacking(true)
	sonic_cry_cooldown_timer = voice_sonic_cry_cooldown
	attack_cooldown = voice_attack_duration
	AudioManager.play_sfx("voiceCry")
	RumbleManager.rumble_sonic_cry()
	
	var enemies := _get_enemies_in_range(voice_sonic_cry_range)
	for enemy in enemies:
		var knockback: Vector2 = (enemy.global_position - global_position).normalized()
		var total_damage := voice_sonic_cry_damage + damage_bonus
		enemy.take_damage(total_damage, knockback * voice_sonic_cry_force)
	
	await get_tree().create_timer(voice_attack_duration).timeout
	player.set_attacking(false)


func attack_voice_operatic_scream() -> void:
	if operatic_scream_cooldown_timer > 0 or attack_cooldown > 0:
		return
	
	player.set_attacking(true)
	operatic_scream_cooldown_timer = voice_operatic_scream_cooldown
	attack_cooldown = voice_attack_duration
	AudioManager.play_sfx("voiceScream")
	RumbleManager.rumble_operatic_scream()
	
	var enemies := _get_enemies_in_range(voice_operatic_scream_range)
	for enemy in enemies:
		var total_damage := voice_operatic_scream_damage + damage_bonus
		enemy.take_damage(total_damage, Vector2.ZERO)
		enemy.set_stunned(voice_operatic_scream_stun)
	
	await get_tree().create_timer(voice_attack_duration).timeout
	player.set_attacking(false)


func _get_enemies_in_range(attack_range: float) -> Array:
	var enemies: Array = []
	var enemy_nodes := get_tree().get_nodes_in_group("enemies")
	for enemy in enemy_nodes:
		if enemy is EnemyBase:
			var dist := global_position.distance_to(enemy.global_position)
			if dist <= attack_range:
				enemies.append(enemy)
	return enemies


func _create_projectile_script(dir: Vector2, speed: float) -> GDScript:
	var script := GDScript.new()
	script.source_code = 'extends Area2D

var direction := Vector2(%f, %f)
var move_speed := %f
var lifetime := 2.0

func _process(delta: float) -> void:
	position += direction * move_speed * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()
' % [dir.x, dir.y, speed]
	script.reload()
	return script


func _show_melee_flash() -> void:
	## Brief white arc in front of the player to show the melee hit area.
	_show_melee_flash_colored(melee_range, Color(1.0, 1.0, 1.0))


func _show_melee_flash_colored(effective_range: float, color: Color) -> void:
	## Brief colored arc in front of the player to show the melee hit area.
	var flash := Sprite2D.new()
	var fw := int(effective_range)
	var fh := 16
	var img := Image.create(fw, fh, false, Image.FORMAT_RGBA8)
	img.fill(Color(color.r, color.g, color.b, 0.7))
	flash.texture = ImageTexture.create_from_image(img)
	flash.z_index = 10
	var offset_x := effective_range * 0.5 if player.facing_right else -effective_range * 0.5
	flash.position = Vector2(offset_x, -12.0)
	player.add_child(flash)
	
	# Fade out and remove
	var tween := player.create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 0.15)
	tween.tween_callback(flash.queue_free)


func _apply_fire_dot(enemy: Node2D, fire_dmg: int) -> void:
	## Apply fire damage over time (ticks every 0.5s for 2 seconds).
	if not is_instance_valid(enemy):
		return
	var ticks := 4
	for i in ticks:
		get_tree().create_timer(0.5 * (i + 1)).timeout.connect(func():
			if is_instance_valid(enemy) and enemy.has_method("take_damage"):
				if not ("is_dead" in enemy and enemy.is_dead):
					enemy.take_damage(fire_dmg, Vector2.ZERO)
		)
