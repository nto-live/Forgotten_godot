class_name PlayerCombat
extends Node2D
## Handles all of Charlie's singing-based combat:
## Core abilities (Up Thrust, Down Thrust, Back Dash) plus equipped singing abilities.
## Replaces gun/projectile weapons with vocal attacks.

@export var melee_range := 28.0
@export var melee_damage := 2
@export var melee_attack_duration := 0.2
@export var melee_knockback_force := 100.0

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

	# Up Thrust: attack + up direction (works grounded and airborne)
	if Input.is_action_pressed("move_up"):
		_singing_up_thrust()
		return

	# Down Thrust: attack + down direction (airborne only)
	if not player.is_on_floor() and Input.is_action_pressed("move_down"):
		_singing_down_thrust()
		return

	# Standard melee singing attack (horizontal)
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


func _singing_up_thrust() -> void:
	## Core singing ability: upward thrust with vocal burst.
	var ability_mgr = get_node_or_null("/root/AbilityManager")
	if ability_mgr and not ability_mgr.use_ability("up_thrust"):
		return  # On cooldown

	player.set_attacking(true)
	attack_cooldown = melee_attack_duration
	AudioManager.play_sfx("attack")

	# Spawn Up Thrust effect
	var effect := UpThrustEffect.new()
	var dmg := melee_damage + damage_bonus
	if ability_mgr:
		dmg = int(ability_mgr.get_effective_damage("up_thrust")) + damage_bonus
	effect.setup(ability_mgr.get_ability("up_thrust") if ability_mgr else null, dmg, player.global_position)
	effect.global_position = player.global_position + Vector2(0, -12.0)
	get_tree().current_scene.add_child(effect)

	# Visual: upward slash flash
	var flash := Sprite2D.new()
	var img := Image.create(12, int(melee_range), false, Image.FORMAT_RGBA8)
	img.fill(Color(0.7, 0.9, 1.0, 0.8))
	flash.texture = ImageTexture.create_from_image(img)
	flash.z_index = 10
	flash.position = Vector2(0, -melee_range * 0.5 - 12.0)
	player.add_child(flash)
	get_tree().create_timer(0.1).timeout.connect(func():
		if is_instance_valid(flash):
			flash.queue_free()
	)

	# Hit enemies above the player (direct detection as backup)
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy_node in enemies:
		if not is_instance_valid(enemy_node) or not enemy_node is Node2D:
			continue
		var enemy := enemy_node as Node2D
		var diff := enemy.global_position - player.global_position
		if diff.y < 0 and diff.y > -melee_range and absf(diff.x) < 16.0:
			if enemy.has_method("take_damage"):
				var total_damage := dmg
				enemy.take_damage(total_damage, Vector2(0, -melee_knockback_force))

	# Upward movement boost (height gain)
	if player.velocity.y > -80.0:
		player.velocity.y = -80.0

	RumbleManager.rumble_melee_hit()
	await get_tree().create_timer(melee_attack_duration).timeout
	player.set_attacking(false)


func _singing_down_thrust() -> void:
	## Core singing ability: downward thrust with resonant dive.
	var ability_mgr = get_node_or_null("/root/AbilityManager")
	if ability_mgr and not ability_mgr.use_ability("down_thrust"):
		return  # On cooldown

	player.set_attacking(true)
	attack_cooldown = melee_attack_duration
	AudioManager.play_sfx("attack")

	# Spawn Down Thrust effect
	var effect := DownThrustEffect.new()
	var dmg := melee_damage + damage_bonus
	if ability_mgr:
		dmg = int(ability_mgr.get_effective_damage("down_thrust")) + damage_bonus
	effect.setup(ability_mgr.get_ability("down_thrust") if ability_mgr else null, dmg, player.global_position)
	effect.global_position = player.global_position
	get_tree().current_scene.add_child(effect)

	# Visual: downward slash flash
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

	# Rapid descent
	player.velocity.y = 200.0

	# Hit enemies below the player (direct detection as backup)
	var hit_something := false
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy_node in enemies:
		if not is_instance_valid(enemy_node) or not enemy_node is Node2D:
			continue
		var enemy := enemy_node as Node2D
		var diff := enemy.global_position - player.global_position
		var x_tolerance := 32.0 if enemy is BossEnemy else 16.0
		if diff.y > 0 and diff.y < melee_range + 16.0 and absf(diff.x) < x_tolerance:
			if enemy.has_method("take_damage"):
				enemy.take_damage(dmg, Vector2(0, melee_knockback_force))
				hit_something = true

	# Pogo bounce on hit
	if hit_something:
		player.velocity.y = -180.0
		RumbleManager.rumble_melee_hit()

	await get_tree().create_timer(melee_attack_duration).timeout
	player.set_attacking(false)


func use_equipped_ability(slot: int) -> void:
	## Use an equipped singing ability from slot 0-3.
	var ability_mgr = get_node_or_null("/root/AbilityManager")
	if not ability_mgr:
		return
	var ability_id: String = ability_mgr.equipped_slots[slot]
	if ability_id.is_empty():
		return
	if not ability_mgr.use_ability(ability_id):
		return  # On cooldown or not unlocked

	player.set_attacking(true)
	attack_cooldown = 0.3

	var ability: SingingAbility = ability_mgr.get_ability(ability_id)
	if not ability:
		player.set_attacking(false)
		return

	var dmg := int(ability_mgr.get_effective_damage(ability_id)) + damage_bonus

	# Spawn generic singing attack effect
	var effect := SingingAttackEffect.new()
	effect.setup(ability, dmg, player.global_position)
	var dir := 1.0 if player.facing_right else -1.0
	effect.global_position = player.global_position + Vector2(dir * ability.ability_range * 0.5, -12.0)

	# Add collision shape based on ability range/aoe
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	var aoe := ability.area_of_effect if ability.area_of_effect > 0 else 16.0
	shape.size = Vector2(ability.ability_range, aoe)
	col.shape = shape
	effect.add_child(col)

	get_tree().current_scene.add_child(effect)
	RumbleManager.rumble_melee_hit()

	await get_tree().create_timer(0.3).timeout
	player.set_attacking(false)


func attack_voice_sonic_cry() -> void:
	if sonic_cry_cooldown_timer > 0 or attack_cooldown > 0:
		return

	# Use equipped ability slot 0 if available, otherwise default voice attack
	var ability_mgr = get_node_or_null("/root/AbilityManager")
	if ability_mgr and ability_mgr.equipped_slots[0] != "":
		use_equipped_ability(0)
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

	# Use equipped ability slot 1 if available, otherwise default voice attack
	var ability_mgr = get_node_or_null("/root/AbilityManager")
	if ability_mgr and ability_mgr.equipped_slots[1] != "":
		use_equipped_ability(1)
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


func _get_enemies_in_range(range_dist: float) -> Array:
	var enemies: Array = []
	var enemy_nodes := get_tree().get_nodes_in_group("enemies")
	for enemy in enemy_nodes:
		if enemy is EnemyBase:
			var dist := global_position.distance_to(enemy.global_position)
			if dist <= range_dist:
				enemies.append(enemy)
	return enemies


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
