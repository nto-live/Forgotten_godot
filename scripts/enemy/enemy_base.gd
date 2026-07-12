class_name EnemyBase
extends CharacterBody2D
## Base class for all enemies. Handles health, damage, knockback, AI detection.

signal defeated(xp_reward: int, cash_reward: int)

@export var health := 3
@export var damage := 1
@export var xp_reward := 10
@export var cash_reward := 5
@export var move_speed := 48.0
@export var detection_range := 160.0
@export var attack_range := 24.0
@export var attack_cooldown := 1.0

## Singing combat pattern system
@export var attack_pattern: Resource
@export var difficulty_tier: int = 1  # 1=Park, 2=Wastelands, 3=City

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer

var current_health: int
var is_stunned := false
var stun_timer := 0.0
var time_since_last_attack := 0.0
var is_dead := false

# Idle patrol state
var _patrol_dir := 1.0
var _patrol_timer := 0.0
var _patrol_pause_timer := 0.0
var _is_patrolling := true
var _spawn_x := 0.0
var _patrol_range := 60.0

# Eye tracking
var _left_eye: Sprite2D = null
var _right_eye: Sprite2D = null
var _eye_base_offset_left := Vector2(-3.0, -16.0)
var _eye_base_offset_right := Vector2(3.0, -16.0)
const EYE_TRACK_RANGE := 2.0  # Max pixels the pupil shifts toward the player

# Pattern execution state
var _pattern_attack_index := 0
var _pattern_cooldown_timer := 0.0
var _telegraph_timer := 0.0
var _is_telegraphing := false
var _is_executing_attack := false
var _aggro_active := false

const GRAVITY := 480.0


func _ready() -> void:
	var multiplier := 1.0
	var bandit_inv = get_node_or_null("/root/BanditInvasion")
	if bandit_inv and bandit_inv.has_method("get_average_threat"):
		var avg_threat: float = bandit_inv.get_average_threat()
		# Scale up to 2.5x health/damage/rewards at max threat (5.0)
		multiplier = 1.0 + (avg_threat / 5.0) * 1.5
		print("[EnemyBase] Dynamic scaling: average threat is %f. Multiplier: %f" % [avg_threat, multiplier])

	health = maxi(1, int(round(health * multiplier)))
	damage = maxi(1, int(round(damage * multiplier)))
	xp_reward = maxi(1, int(round(xp_reward * multiplier)))
	cash_reward = maxi(1, int(round(cash_reward * multiplier)))

	current_health = health
	add_to_group("enemies")
	_setup_sprite()
	_setup_eyes()
	if multiplier > 1.0:
		var blend_factor := clampf((multiplier - 1.0) / 1.5, 0.0, 0.75)
		modulate = modulate.lerp(Color(1.0, 0.3, 0.2), blend_factor)
	# Randomize patrol behavior
	_spawn_x = global_position.x
	_patrol_dir = 1.0 if randf() > 0.5 else -1.0
	_patrol_timer = randf_range(1.0, 3.0)
	_patrol_range = randf_range(40.0, 80.0)


func _setup_sprite() -> void:
	## If the sprite has no texture, generate a colored placeholder body.
	if not sprite or sprite.texture != null:
		return
	
	# Generate a visible placeholder body (white base, tinted by self.modulate)
	var w := 12
	var h := 24
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0))
	# Darker border for definition
	for px in range(w):
		img.set_pixel(px, 0, Color(0.7, 0.7, 0.7))
		img.set_pixel(px, h - 1, Color(0.7, 0.7, 0.7))
	for py in range(h):
		img.set_pixel(0, py, Color(0.7, 0.7, 0.7))
		img.set_pixel(w - 1, py, Color(0.7, 0.7, 0.7))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _setup_eyes() -> void:
	## Create two small white eye sprites with black pupils that track the player.
	_left_eye = _create_eye_sprite()
	_left_eye.position = _eye_base_offset_left
	add_child(_left_eye)
	
	_right_eye = _create_eye_sprite()
	_right_eye.position = _eye_base_offset_right
	add_child(_right_eye)
	
	# Angry eyebrows — angled down toward the center
	var left_brow := _create_eyebrow_sprite(true)
	left_brow.position = _eye_base_offset_left + Vector2(0, -3.0)
	add_child(left_brow)
	
	var right_brow := _create_eyebrow_sprite(false)
	right_brow.position = _eye_base_offset_right + Vector2(0, -3.0)
	add_child(right_brow)


func _create_eye_sprite() -> Sprite2D:
	## Build a 4x4 eye: white sclera with a black pupil dot.
	var eye := Sprite2D.new()
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	# White sclera (rounded-ish via corners transparent)
	img.fill(Color(1.0, 1.0, 1.0))
	img.set_pixel(0, 0, Color(0, 0, 0, 0))
	img.set_pixel(3, 0, Color(0, 0, 0, 0))
	img.set_pixel(0, 3, Color(0, 0, 0, 0))
	img.set_pixel(3, 3, Color(0, 0, 0, 0))
	# Center pupil
	img.set_pixel(1, 1, Color(0.05, 0.05, 0.05))
	img.set_pixel(2, 1, Color(0.05, 0.05, 0.05))
	img.set_pixel(1, 2, Color(0.05, 0.05, 0.05))
	img.set_pixel(2, 2, Color(0.05, 0.05, 0.05))
	eye.texture = ImageTexture.create_from_image(img)
	eye.z_index = 12
	return eye


func _create_eyebrow_sprite(is_left: bool) -> Sprite2D:
	## Build a 5x2 angry eyebrow angled down toward the center.
	var brow := Sprite2D.new()
	var img := Image.create(5, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	if is_left:
		# Left brow: high on outer edge, low on inner edge  ╲
		img.set_pixel(0, 0, Color(0.1, 0.1, 0.1))
		img.set_pixel(1, 0, Color(0.1, 0.1, 0.1))
		img.set_pixel(2, 0, Color(0.1, 0.1, 0.1))
		img.set_pixel(2, 1, Color(0.1, 0.1, 0.1))
		img.set_pixel(3, 1, Color(0.1, 0.1, 0.1))
		img.set_pixel(4, 1, Color(0.1, 0.1, 0.1))
	else:
		# Right brow: low on inner edge, high on outer edge  ╱
		img.set_pixel(0, 1, Color(0.1, 0.1, 0.1))
		img.set_pixel(1, 1, Color(0.1, 0.1, 0.1))
		img.set_pixel(2, 1, Color(0.1, 0.1, 0.1))
		img.set_pixel(2, 0, Color(0.1, 0.1, 0.1))
		img.set_pixel(3, 0, Color(0.1, 0.1, 0.1))
		img.set_pixel(4, 0, Color(0.1, 0.1, 0.1))
	brow.texture = ImageTexture.create_from_image(img)
	brow.z_index = 13
	return brow


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	# Kill enemies that fall off the world (no rewards)
	if global_position.y > 300.0:
		_die_silent()
		return
	
	time_since_last_attack += delta
	
	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0:
			is_stunned = false
		velocity.x = 0.0
	else:
		_ai_behavior(delta)
	
	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	
	move_and_slide()
	_update_sprite_direction()
	_update_eye_tracking()


func _ai_behavior(delta: float) -> void:
	# Override in subclasses for specific AI
	var player := _find_player()

	# Pattern-based AI (if pattern is assigned)
	if attack_pattern and player:
		_pattern_ai_behavior(delta, player)
		return

	if player:
		var dist := global_position.distance_to(player.global_position)
		if dist <= detection_range:
			if dist <= attack_range:
				_attack_player(player)
			else:
				_move_toward_player(player)
			return

	# No player in range — idle patrol
	_idle_patrol(delta)


func _pattern_ai_behavior(delta: float, player: Node2D) -> void:
	## Pattern-based AI: aggro detection, telegraph, then attack cycle.
	var dist := global_position.distance_to(player.global_position)
	var aggro_dist = attack_pattern.aggro_range if attack_pattern.aggro_range > 0 else detection_range

	# Check aggro range
	if dist > aggro_dist:
		_aggro_active = false
		_idle_patrol(delta)
		return

	_aggro_active = true

	# Handle telegraph (wind-up before attack)
	if _is_telegraphing:
		_telegraph_timer -= delta
		if _telegraph_timer <= 0.0:
			_is_telegraphing = false
			_execute_pattern_attack(player)
		else:
			# Flash white during telegraph to signal incoming attack
			modulate = Color(1.5, 1.5, 1.5) if fmod(_telegraph_timer, 0.2) < 0.1 else Color(1.0, 1.0, 1.0)
			velocity.x = 0.0
		return

	# Handle cooldown between attacks
	if _pattern_cooldown_timer > 0.0:
		_pattern_cooldown_timer -= delta
		# Movement during cooldown based on pattern type
		_pattern_movement(player)
		return

	# Ready to start next attack — check if in range
	if attack_pattern.attacks.size() == 0:
		_pattern_movement(player)
		return

	var current_attack = attack_pattern.attacks[_pattern_attack_index]
	if dist <= current_attack.attack_range:
		# Start telegraph
		_is_telegraphing = true
		_telegraph_timer = attack_pattern.telegraph_duration
		velocity.x = 0.0
	else:
		_pattern_movement(player)


func _execute_pattern_attack(player: Node2D) -> void:
	## Execute the current attack in the pattern cycle.
	modulate = Color(1.0, 1.0, 1.0)  # Reset telegraph flash
	if attack_pattern.attacks.size() == 0:
		return

	var current_attack = attack_pattern.attacks[_pattern_attack_index]
	var dist := global_position.distance_to(player.global_position)

	if dist <= current_attack.attack_range * 1.5:
		# Deal damage
		var knockback_dir := (player.global_position - global_position).normalized()
		if player.has_method("apply_hit"):
			player.apply_hit(current_attack.damage, knockback_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 16.0)

	# Advance to next attack in pattern
	_pattern_attack_index = (_pattern_attack_index + 1) % attack_pattern.attacks.size()
	_pattern_cooldown_timer = attack_pattern.cooldown_between_attacks


func _pattern_movement(player: Node2D) -> void:
	## Move based on the pattern's movement_type.
	if not attack_pattern:
		return
	match attack_pattern.movement_type:
		"chase":
			_move_toward_player(player)
		"patrol":
			_idle_patrol(0.016)
		"strafe":
			# Move perpendicular to player
			var dir = sign(player.global_position.x - global_position.x)
			velocity.x = -dir * move_speed * 0.6
		"stationary":
			velocity.x = 0.0
		_:
			_move_toward_player(player)


func _idle_patrol(delta: float) -> void:
	## Wander back and forth near spawn point with random pauses.
	if _patrol_pause_timer > 0:
		_patrol_pause_timer -= delta
		velocity.x = 0.0
		return
	
	_patrol_timer -= delta
	if _patrol_timer <= 0:
		# Change direction or pause
		if randf() < 0.3:
			# Pause briefly
			_patrol_pause_timer = randf_range(0.5, 1.5)
			velocity.x = 0.0
		else:
			_patrol_dir = -_patrol_dir
		_patrol_timer = randf_range(1.0, 2.5)
	
	# Stay within patrol range of spawn
	var dist_from_spawn := global_position.x - _spawn_x
	if dist_from_spawn > _patrol_range:
		_patrol_dir = -1.0
	elif dist_from_spawn < -_patrol_range:
		_patrol_dir = 1.0
	
	# Enemies believe running off ledges is the fastest way down —
	# no edge avoidance. They'll walk right off platforms.
	
	velocity.x = _patrol_dir * move_speed * 0.4


func _is_near_edge() -> bool:
	## Cast a ray downward ahead of the enemy to check for floor.
	var space_state := get_world_2d().direct_space_state
	if not space_state:
		return false
	var check_offset := _patrol_dir * 16.0
	var ray_origin := global_position + Vector2(check_offset, 0.0)
	var ray_end := ray_origin + Vector2(0.0, 24.0)
	var query := PhysicsRayQueryParameters2D.create(ray_origin, ray_end, 4)  # Layer 4 = ground
	query.exclude = [get_rid()]
	var result := space_state.intersect_ray(query)
	return result.is_empty()


func _move_toward_player(player: Node2D) -> void:
	var dir: float = sign(player.global_position.x - global_position.x)
	velocity.x = dir * move_speed


func _attack_player(player: Node2D) -> void:
	if time_since_last_attack < attack_cooldown:
		return
	time_since_last_attack = 0.0
	
	var knockback_dir := (player.global_position - global_position).normalized()
	if player.has_method("apply_hit"):
		player.apply_hit(damage, knockback_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 16.0)


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	current_health -= damage_amount
	
	if knockback != Vector2.ZERO:
		velocity = knockback
	
	AudioManager.play_sfx("hit")
	
	if current_health <= 0:
		die()


func die() -> void:
	is_dead = true
	defeated.emit(xp_reward, cash_reward)
	
	# Grant rewards to player
	var player_stats := GameManager.player_stats
	if player_stats:
		player_stats.add_xp(xp_reward)
		player_stats.add_cash(cash_reward)
	
	# Drop Red Orbs based on tier and luck
	var _EnemyLootDropper = preload("res://scripts/enemy/enemy_loot_dropper.gd")
	_EnemyLootDropper.drop_red_orbs(global_position, difficulty_tier, get_tree())
	
	AudioManager.play_sfx("coin")
	
	# Notify level
	var level_node := get_tree().get_first_node_in_group("level")
	if level_node and level_node.has_method("register_enemy_defeated"):
		level_node.register_enemy_defeated()
	
	queue_free()


func _die_silent() -> void:
	## Remove enemy without granting rewards (used for fall-off-world cleanup).
	is_dead = true
	var level_node := get_tree().get_first_node_in_group("level")
	if level_node and level_node.has_method("register_enemy_defeated"):
		level_node.register_enemy_defeated()
	queue_free()


func set_stunned(duration: float) -> void:
	is_stunned = true
	stun_timer = duration


func _find_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as Node2D
	return null


func _update_sprite_direction() -> void:
	if not sprite:
		return
	if velocity.x < -1.0:
		sprite.flip_h = true
	elif velocity.x > 1.0:
		sprite.flip_h = false


func _update_eye_tracking() -> void:
	## Shift eye positions toward the player to create a "watching you" effect.
	if not _left_eye or not _right_eye:
		return
	
	var player := _find_player()
	if not player:
		# Reset to center
		_left_eye.position = _eye_base_offset_left
		_right_eye.position = _eye_base_offset_right
		return
	
	# Calculate direction to player and clamp the offset
	var dir_to_player := (player.global_position - global_position).normalized()
	var eye_shift := dir_to_player * EYE_TRACK_RANGE
	
	# Flip eye base positions when sprite is flipped
	var flip_x := -1.0 if sprite and sprite.flip_h else 1.0
	var left_base := Vector2(_eye_base_offset_left.x * flip_x, _eye_base_offset_left.y)
	var right_base := Vector2(_eye_base_offset_right.x * flip_x, _eye_base_offset_right.y)
	
	_left_eye.position = left_base + eye_shift
	_right_eye.position = right_base + eye_shift
