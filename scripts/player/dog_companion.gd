class_name DogCompanion
extends CharacterBody2D
## Dog companion that follows Charlie and grows through three phases:
## 1. Puppy - Cosmetic only, follows Charlie
## 2. Adult - Barks at enemies (minor distraction/stun)
## 3. Monster - Autonomous combat ally (post-sabbatical)

enum DogPhase { PUPPY, ADULT, MONSTER }

signal phase_changed(new_phase: DogPhase)

@export var current_phase: DogPhase = DogPhase.PUPPY
@export var follow_distance := 32.0
@export var follow_speed := 64.0

# Adult phase
@export var bark_range := 80.0
@export var bark_cooldown := 3.0
@export var bark_stun_duration := 0.5

# Monster phase
@export var monster_damage := 3
@export var monster_attack_range := 32.0
@export var monster_attack_cooldown := 1.5
@export var monster_knockback_force := 160.0
@export var monster_max_hp := 50
@export var monster_speed := 96.0
@export var monster_detection_range := 240.0
@export var monster_heal_rate := 2.0

# Park wander mode
@export var park_wander_speed := 30.0
@export var park_bark_min_interval := 2.0
@export var park_bark_max_interval := 8.0

@onready var sprite: Sprite2D = $Sprite2D

var target: Node2D
var bark_timer := 0.0
var monster_current_hp: int
var monster_attack_timer := 0.0
var current_target: Node2D
var is_retreating := false
var is_adopted := false
var pois_cleared_count := 0
var pois_to_adult := 5
var _heal_accumulator := 0.0

# Park mode state
var _park_mode := false
var _park_bounds: Rect2 = Rect2(0, 0, 320, 240)
var _park_wander_direction: Vector2 = Vector2.ZERO
var _park_wander_timer := 0.0
var _park_bark_timer := 0.0


func _ready() -> void:
	add_to_group("dog_companion")
	monster_current_hp = monster_max_hp
	_find_target()
	# Check if park mode was set via metadata before _ready
	if has_meta("park_mode") and get_meta("park_mode"):
		_park_mode = true
	if has_meta("park_bounds"):
		_park_bounds = get_meta("park_bounds")
	if _park_mode:
		_park_pick_new_wander()
		_park_bark_timer = randf_range(park_bark_min_interval, park_bark_max_interval)


func _physics_process(delta: float) -> void:
	# Park wander mode — independent behavior, does not follow player
	if _park_mode:
		_park_behavior(delta)
		move_and_slide()
		return

	if not target:
		_find_target()
		return
	
	if bark_timer > 0:
		bark_timer -= delta
	if monster_attack_timer > 0:
		monster_attack_timer -= delta
	
	match current_phase:
		DogPhase.PUPPY:
			_follow_behavior(delta)
		DogPhase.ADULT:
			_follow_behavior(delta)
			_bark_at_enemies()
		DogPhase.MONSTER:
			_monster_behavior(delta)
	
	move_and_slide()


func _find_target() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		target = players[0]


func _follow_behavior(_delta: float) -> void:
	if not target:
		return
	var dist := global_position.distance_to(target.global_position)
	if dist > follow_distance:
		var dir := (target.global_position - global_position).normalized()
		velocity = dir * follow_speed
		if sprite:
			sprite.flip_h = dir.x < 0
	else:
		velocity = Vector2.ZERO


func _bark_at_enemies() -> void:
	if bark_timer > 0:
		return
	
	var enemies := get_tree().get_nodes_in_group("enemies")
	var barked := false
	for enemy in enemies:
		if enemy is EnemyBase:
			var dist := global_position.distance_to(enemy.global_position)
			if dist <= bark_range:
				enemy.set_stunned(bark_stun_duration)
				barked = true
	
	if barked:
		bark_timer = bark_cooldown
		AudioManager.play_sfx("dogBark")


func _monster_behavior(delta: float) -> void:
	if is_retreating:
		_follow_behavior(delta)
		_heal_accumulator += delta * monster_heal_rate
		var heal_amount := int(_heal_accumulator)
		if heal_amount > 0:
			monster_current_hp += heal_amount
			_heal_accumulator -= float(heal_amount)
		if monster_current_hp >= monster_max_hp:
			monster_current_hp = monster_max_hp
			_heal_accumulator = 0.0
			is_retreating = false
		return
	
	# Find nearest enemy
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_dist := INF
	for enemy in enemies:
		var dist := global_position.distance_to(enemy.global_position)
		if dist < nearest_dist and dist <= monster_detection_range:
			nearest_dist = dist
			nearest = enemy
	
	if not nearest:
		_follow_behavior(delta)
		return
	
	current_target = nearest
	if nearest_dist > monster_attack_range:
		var dir := (nearest.global_position - global_position).normalized()
		velocity = dir * monster_speed
		if sprite:
			sprite.flip_h = dir.x < 0
	else:
		velocity = Vector2.ZERO
		_attack_enemy(nearest)


func _attack_enemy(enemy_node: Node2D) -> void:
	if monster_attack_timer > 0:
		return
	if not enemy_node is EnemyBase:
		return
	
	monster_attack_timer = monster_attack_cooldown
	var knockback_dir := (enemy_node.global_position - global_position).normalized()
	(enemy_node as EnemyBase).take_damage(monster_damage, knockback_dir * monster_knockback_force)
	AudioManager.play_sfx("dogAttack")


func take_damage(dmg: int) -> void:
	if current_phase != DogPhase.MONSTER:
		return
	monster_current_hp -= dmg
	if monster_current_hp <= 0:
		monster_current_hp = 1
		is_retreating = true


func adopt_dog() -> void:
	is_adopted = true
	# Notify sabbatical system if available
	var sabbatical := get_tree().get_first_node_in_group("sabbatical")
	if sabbatical and sabbatical.has_method("set_dog_companion"):
		sabbatical.set_dog_companion(true)


func on_poi_cleared() -> void:
	if current_phase != DogPhase.PUPPY or not is_adopted:
		return
	pois_cleared_count += 1
	if pois_cleared_count >= pois_to_adult:
		upgrade_to_adult()


func upgrade_to_adult() -> void:
	if current_phase != DogPhase.PUPPY:
		return
	current_phase = DogPhase.ADULT
	phase_changed.emit(DogPhase.ADULT)
	AudioManager.play_sfx("dogUpgrade")


func upgrade_to_monster() -> void:
	if current_phase == DogPhase.MONSTER:
		return
	# Ensure we go through ADULT phase first
	if current_phase == DogPhase.PUPPY:
		upgrade_to_adult()
	current_phase = DogPhase.MONSTER
	monster_current_hp = monster_max_hp
	phase_changed.emit(DogPhase.MONSTER)
	AudioManager.play_sfx("dogMonsterUpgrade")


# ---------------------------------------------------------------------------
# Park Wander Mode
# ---------------------------------------------------------------------------

## Enables or disables park wander mode.
func set_park_mode(enabled: bool, bounds: Rect2 = Rect2(0, 0, 320, 240)) -> void:
	_park_mode = enabled
	_park_bounds = bounds
	if enabled:
		_park_pick_new_wander()
		_park_bark_timer = randf_range(park_bark_min_interval, park_bark_max_interval)


## Park behavior: random wander within bounds, bark/pant at intervals.
func _park_behavior(delta: float) -> void:
	# Wander timer
	_park_wander_timer -= delta
	if _park_wander_timer <= 0.0:
		_park_pick_new_wander()

	# Move in wander direction
	velocity = _park_wander_direction * park_wander_speed

	# Keep within park bounds
	var next_pos := global_position + velocity * delta
	if not _park_bounds.has_point(next_pos):
		_park_wander_direction = -_park_wander_direction
		velocity = _park_wander_direction * park_wander_speed

	if sprite:
		sprite.flip_h = velocity.x < 0

	# Bark/pant timer
	_park_bark_timer -= delta
	if _park_bark_timer <= 0.0:
		AudioManager.play_sfx("dogBark")
		_park_bark_timer = randf_range(park_bark_min_interval, park_bark_max_interval)


## Picks a new random wander direction and duration for park mode.
func _park_pick_new_wander() -> void:
	_park_wander_direction = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()
	_park_wander_timer = randf_range(2.0, 5.0)
