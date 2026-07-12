class_name LastMaestros
extends BossController
## The Last Maestros — the Final Boss of the critical path.
## 3 phases: Opening Act, Crescendo, Finale.
## On defeat: shows Kill/Befriend UI instead of normal death.

var _player: Node2D = null
var _attack_timer := 0.0
var _telegraph_timer := 0.0
var _is_telegraphing := false
var _phase_speed := 50.0
var _sprite: ColorRect
var _attack_index := 0


func _ready() -> void:
	boss_name = "The Last Maestros"
	max_hp = 150

	# Phase 1: Opening Act — slow singing projectiles
	var phase1 := EnemyPattern.new()
	phase1.pattern_name = "Opening Act"
	phase1.telegraph_duration = 0.5
	phase1.cooldown_between_attacks = 2.0
	phase1.movement_type = "chase"
	phase1.aggro_range = 300.0
	var atk1 := EnemyAttack.new()
	atk1.attack_name = "Singing Note"
	atk1.damage = 2
	atk1.attack_range = 100.0
	var atk2 := EnemyAttack.new()
	atk2.attack_name = "Vocal Slash"
	atk2.damage = 3
	atk2.attack_range = 32.0
	phase1.attacks = [atk1, atk2]

	# Phase 2: Crescendo — faster + AoE shockwave
	var phase2 := EnemyPattern.new()
	phase2.pattern_name = "Crescendo"
	phase2.telegraph_duration = 0.4
	phase2.cooldown_between_attacks = 1.5
	phase2.movement_type = "strafe"
	phase2.aggro_range = 300.0
	var atk3 := EnemyAttack.new()
	atk3.attack_name = "Fast Note"
	atk3.damage = 3
	atk3.attack_range = 120.0
	var atk4 := EnemyAttack.new()
	atk4.attack_name = "Shockwave"
	atk4.damage = 4
	atk4.attack_range = 60.0
	phase2.attacks = [atk3, atk4]

	# Phase 3: Finale — rapid combo, teleport movement
	var phase3 := EnemyPattern.new()
	phase3.pattern_name = "Finale"
	phase3.telegraph_duration = 0.25
	phase3.cooldown_between_attacks = 0.8
	phase3.movement_type = "chase"
	phase3.aggro_range = 300.0
	var atk5 := EnemyAttack.new()
	atk5.attack_name = "Rapid Slash"
	atk5.damage = 4
	atk5.attack_range = 32.0
	var atk6 := EnemyAttack.new()
	atk6.attack_name = "Desperation Bolt"
	atk6.damage = 5
	atk6.attack_range = 140.0
	var atk7 := EnemyAttack.new()
	atk7.attack_name = "Finale Strike"
	atk7.damage = 6
	atk7.attack_range = 40.0
	phase3.attacks = [atk5, atk6, atk7]

	phases = [phase1, phase2, phase3]

	super._ready()
	_phase_speed = 50.0
	_create_placeholder_sprite()
	add_to_group("enemies")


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
		modulate = Color(1.8, 1.0, 1.8) if fmod(_telegraph_timer, 0.15) < 0.075 else Color(1.0, 1.0, 1.0)
		if _telegraph_timer <= 0.0:
			_is_telegraphing = false
			_execute_attack()
		return

	# Cooldown
	_attack_timer -= delta
	if _attack_timer > 0.0:
		_do_movement(delta, pattern)
		return

	# Check attack range
	var dist := global_position.distance_to(_player.global_position)
	var current_attack: EnemyAttack = null
	if pattern.attacks.size() > 0:
		current_attack = pattern.attacks[_attack_index % pattern.attacks.size()]

	if current_attack and dist <= current_attack.attack_range * 1.2:
		_is_telegraphing = true
		_telegraph_timer = pattern.telegraph_duration
		velocity = Vector2.ZERO
	else:
		_do_movement(delta, pattern)

	# Gravity
	if not is_on_floor():
		velocity.y += 480.0 * delta
	move_and_slide()


func _do_movement(delta: float, pattern: EnemyPattern) -> void:
	if _player == null:
		return

	match pattern.movement_type:
		"chase":
			var dir: float = sign(_player.global_position.x - global_position.x)
			velocity.x = dir * _phase_speed
		"strafe":
			var dir: float = sign(_player.global_position.x - global_position.x)
			velocity.x = -dir * _phase_speed * 0.7
		_:
			var dir: float = sign(_player.global_position.x - global_position.x)
			velocity.x = dir * _phase_speed

	if not is_on_floor():
		velocity.y += 480.0 * delta
	move_and_slide()

	# Flip sprite
	if _sprite and _player:
		var dir: float = sign(_player.global_position.x - global_position.x)
		_sprite.scale.x = -1.0 if dir < 0.0 else 1.0


func _execute_attack() -> void:
	modulate = Color(1.0, 1.0, 1.0)
	var pattern := get_current_pattern()
	if pattern == null or pattern.attacks.is_empty():
		return

	var attack: EnemyAttack = pattern.attacks[_attack_index % pattern.attacks.size()]
	_attack_index += 1

	if _player == null:
		return

	var dist := global_position.distance_to(_player.global_position)
	if dist <= attack.attack_range * 1.5:
		var knockback_dir := (_player.global_position - global_position).normalized()
		if _player.has_method("apply_hit"):
			_player.apply_hit(attack.damage, knockback_dir * 140.0)

	_attack_timer = pattern.cooldown_between_attacks


func _on_phase_entered(phase_index: int) -> void:
	match phase_index:
		1:
			_phase_speed = 70.0
			if _sprite:
				_sprite.color = Color(0.6, 0.2, 0.8)
		2:
			_phase_speed = 95.0
			if _sprite:
				_sprite.color = Color(0.9, 0.1, 0.3)


func _on_defeated() -> void:
	_is_defeated = true
	velocity = Vector2.ZERO

	# Hide boss health bar
	var boss_bar := get_tree().get_first_node_in_group("boss_health_bar")
	if boss_bar and boss_bar is BossHealthBar:
		boss_bar.hide_boss()

	# Show Kill/Befriend UI instead of normal death flow.
	var choice_ui = get_tree().get_first_node_in_group("kill_befriend_ui")
	if choice_ui and choice_ui.has_method("show_choice"):
		choice_ui.show_choice()
	else:
		# Fallback: emit defeated and let parent handle it.
		boss_defeated.emit()


func _find_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as Node2D
	return null


func _create_placeholder_sprite() -> void:
	_sprite = ColorRect.new()
	_sprite.color = Color(0.5, 0.1, 0.7)
	_sprite.size = Vector2(24, 40)
	_sprite.position = Vector2(-12, -40)
	add_child(_sprite)

	# Collision shape
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 40)
	collision.shape = shape
	collision.position = Vector2(0, -20)
	add_child(collision)
