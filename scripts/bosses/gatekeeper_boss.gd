class_name GatekeeperBoss
extends BossController
## The Gatekeeper — connector 2 boss guarding the path to the City.
## 2 phases: melee combo then adds ranged projectile with faster movement.

var _player: Node2D = null
var _attack_timer := 0.0
var _telegraph_timer := 0.0
var _is_telegraphing := false
var _phase_speed := 60.0
var _sprite: ColorRect


func _ready() -> void:
	boss_name = "The Gatekeeper"
	max_hp = 80

	# Build phases programmatically
	var phase1 := EnemyPattern.new()
	phase1.pattern_name = "Melee Combo"
	phase1.telegraph_duration = 0.4
	phase1.cooldown_between_attacks = 1.5
	phase1.movement_type = "chase"
	phase1.aggro_range = 200.0
	var atk1 := EnemyAttack.new()
	atk1.attack_name = "Punch"
	atk1.damage = 2
	atk1.attack_range = 28.0
	var atk2 := EnemyAttack.new()
	atk2.attack_name = "Uppercut"
	atk2.damage = 3
	atk2.attack_range = 28.0
	var atk3 := EnemyAttack.new()
	atk3.attack_name = "Slam"
	atk3.damage = 4
	atk3.attack_range = 32.0
	phase1.attacks = [atk1, atk2, atk3]

	var phase2 := EnemyPattern.new()
	phase2.pattern_name = "Ranged Fury"
	phase2.telegraph_duration = 0.3
	phase2.cooldown_between_attacks = 1.0
	phase2.movement_type = "chase"
	phase2.aggro_range = 250.0
	var atk4 := EnemyAttack.new()
	atk4.attack_name = "Quick Punch"
	atk4.damage = 3
	atk4.attack_range = 28.0
	var atk5 := EnemyAttack.new()
	atk5.attack_name = "Ranged Bolt"
	atk5.damage = 2
	atk5.attack_range = 120.0
	phase2.attacks = [atk4, atk5]

	phases = [phase1, phase2]

	super._ready()
	_phase_speed = 60.0
	_create_placeholder_sprite()
	add_to_group("enemies")

	boss_defeated.connect(_on_gatekeeper_defeated)


func _physics_process(delta: float) -> void:
	if _is_defeated:
		return

	_player = _find_player()
	if _player == null:
		return

	var pattern := get_current_pattern()
	if pattern == null:
		return

	# Telegraph
	if _is_telegraphing:
		_telegraph_timer -= delta
		modulate = Color(1.5, 1.5, 1.5) if fmod(_telegraph_timer, 0.2) < 0.1 else Color(1.0, 1.0, 1.0)
		if _telegraph_timer <= 0.0:
			_is_telegraphing = false
			_execute_attack()
		return

	# Cooldown
	_attack_timer -= delta
	if _attack_timer > 0.0:
		_move_toward_player(delta)
		return

	# Check attack range
	var dist := global_position.distance_to(_player.global_position)
	var current_attack: EnemyAttack = null
	if pattern.attacks.size() > 0:
		current_attack = pattern.attacks[0]

	if current_attack and dist <= current_attack.attack_range * 1.2:
		_is_telegraphing = true
		_telegraph_timer = pattern.telegraph_duration
		velocity = Vector2.ZERO
	else:
		_move_toward_player(delta)

	# Gravity
	if not is_on_floor():
		velocity.y += 480.0 * delta
	move_and_slide()


func _move_toward_player(delta: float) -> void:
	if _player == null:
		return
	var dir := sign(_player.global_position.x - global_position.x)
	velocity.x = dir * _phase_speed

	if not is_on_floor():
		velocity.y += 480.0 * delta
	move_and_slide()

	# Flip sprite
	if _sprite:
		_sprite.scale.x = -1.0 if dir < 0 else 1.0


func _execute_attack() -> void:
	modulate = Color(1.0, 1.0, 1.0)
	var pattern := get_current_pattern()
	if pattern == null or pattern.attacks.is_empty():
		return

	var attack: EnemyAttack = pattern.attacks[randi() % pattern.attacks.size()]
	if _player == null:
		return

	var dist := global_position.distance_to(_player.global_position)
	if dist <= attack.attack_range * 1.5:
		var knockback_dir := (_player.global_position - global_position).normalized()
		if _player.has_method("apply_hit"):
			_player.apply_hit(attack.damage, knockback_dir * 120.0)

	_attack_timer = pattern.cooldown_between_attacks


func _on_phase_entered(phase_index: int) -> void:
	# Phase 2: faster movement
	if phase_index >= 1:
		_phase_speed = 85.0
		if _sprite:
			_sprite.color = Color(1.0, 0.4, 0.1)


func _on_gatekeeper_defeated() -> void:
	# Unlock city region and transition after a brief pause.
	OverworldRegionManager.unlock_region("city_center")
	_start_victory_transition()


func _start_victory_transition() -> void:
	await get_tree().create_timer(2.0).timeout
	OverworldRegionManager.authorize_transition()
	OverworldRegionManager.enter_region("city_center", "entrance")


func _find_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as Node2D
	return null


func _create_placeholder_sprite() -> void:
	_sprite = ColorRect.new()
	_sprite.color = Color(1.0, 0.6, 0.0)
	_sprite.size = Vector2(20, 32)
	_sprite.position = Vector2(-10, -32)
	add_child(_sprite)

	# Collision shape
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 32)
	collision.shape = shape
	collision.position = Vector2(0, -16)
	add_child(collision)
