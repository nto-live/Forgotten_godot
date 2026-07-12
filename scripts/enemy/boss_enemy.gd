class_name BossEnemy
extends EnemyBase
## Boss enemy with multiple tiers/phases and special attacks.

signal phase_changed(new_phase: int)

@export var boss_name := "Boss"
@export var total_phases := 3
@export var phase_health: Array[int] = [10, 15, 20]

# Phase-specific colors for visual distinction
var phase_colors := [
	Color(1.0, 1.0, 1.0),        # Phase 0: Neutral white
	Color(1.0, 0.6, 0.6),        # Phase 1: Light red
	Color(1.0, 0.2, 0.2)         # Phase 2: Deep red
]

var current_phase := 0
var phase_hp_thresholds: Array[float] = []


func _ready() -> void:
	super._ready()
	health = 0
	for hp in phase_health:
		health += hp
	current_health = health
	
	# Calculate phase thresholds
	var accumulated := 0
	for i in total_phases:
		accumulated += phase_health[i]
		phase_hp_thresholds.append(float(health - accumulated) / float(health))
	
	# Play scream sound when boss appears
	AudioManager.play_sfx("voiceScream")


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	super.take_damage(damage_amount, knockback)
	
	if is_dead:
		return
	
	# Update boss health bar
	if has_meta("boss_bar"):
		var bar = get_meta("boss_bar")
		if is_instance_valid(bar) and bar.has_method("update_health"):
			bar.update_health(current_health)
	
	# Check phase transitions
	var hp_ratio := float(current_health) / float(health)
	for i in range(current_phase + 1, total_phases):
		if hp_ratio <= phase_hp_thresholds[i - 1]:
			current_phase = i
			phase_changed.emit(current_phase)
			_on_phase_change(current_phase)
			break


func _on_phase_change(new_phase: int) -> void:
	# Override in specific boss subclasses for phase-specific behavior
	move_speed *= 1.2
	damage += 1
	
	# Apply phase-specific color tint
	if new_phase < phase_colors.size():
		modulate = phase_colors[new_phase]


func _ai_behavior(_delta: float) -> void:
	var player := _find_player()
	if not player:
		return
	
	match current_phase:
		0: _phase_one_behavior(player)
		1: _phase_two_behavior(player)
		_: _phase_three_behavior(player)


func _phase_one_behavior(player: Node2D) -> void:
	# Basic chase and attack
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		velocity.x = 0.0
		_attack_player(player)
	elif dist <= detection_range:
		_move_toward_player(player)
	else:
		velocity.x = 0.0


func _phase_two_behavior(player: Node2D) -> void:
	# More aggressive, faster
	_phase_one_behavior(player)


func _phase_three_behavior(player: Node2D) -> void:
	# Enraged - very fast
	_phase_one_behavior(player)
