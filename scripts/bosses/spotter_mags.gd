# scripts/bosses/spotter_mags.gd
# Spotter Mags — Patrol Tower boss. Drops sniper rifle on defeat.
# Street-style vertical climb boss with ranged attacks.
extends "res://scripts/enemy/boss_enemy.gd"
class_name SpotterMags

signal sniper_rifle_dropped

@export var sniper_shot_damage: int = 4
@export var sniper_shot_cooldown: float = 3.0
@export var retreat_distance: float = 120.0

var sniper_shot_timer: float = 0.0


func _ready() -> void:
	boss_name = "Spotter Mags"
	total_phases = 3
	phase_health = [12, 15, 18]
	detection_range = 200.0
	attack_range = 160.0
	move_speed = 40.0
	damage = 2
	super._ready()
	self.modulate = Color(0.2, 0.8, 0.7)


func _phase_one_behavior(player: Node2D) -> void:
	# Ranged sniper shots from elevated position
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		_attempt_sniper_shot(player)
	elif dist <= detection_range:
		_maintain_distance(player)


func _phase_two_behavior(player: Node2D) -> void:
	# Faster shots, throws smoke grenades
	sniper_shot_cooldown = 2.0
	_phase_one_behavior(player)


func _phase_three_behavior(player: Node2D) -> void:
	# Desperate close-range combat mixed with shots
	sniper_shot_cooldown = 1.5
	var dist := global_position.distance_to(player.global_position)
	if dist <= 40.0:
		_attack_player(player)
	else:
		_attempt_sniper_shot(player)


func _attempt_sniper_shot(player: Node2D) -> void:
	if sniper_shot_timer <= 0.0:
		sniper_shot_timer = sniper_shot_cooldown
		_fire_sniper_shot(player)


func _fire_sniper_shot(_player: Node2D) -> void:
	# Instantiate projectile toward player
	pass


func _maintain_distance(player: Node2D) -> void:
	var dist := global_position.distance_to(player.global_position)
	if dist < retreat_distance:
		var dir := (global_position - player.global_position).normalized()
		velocity = dir * move_speed
	else:
		velocity = Vector2.ZERO


func _process(delta: float) -> void:
	super._process(delta)
	if sniper_shot_timer > 0.0:
		sniper_shot_timer -= delta


func _on_phase_change(new_phase: int) -> void:
	super._on_phase_change(new_phase)
	# Flash warning on phase change
	pass


func _on_defeated() -> void:
	sniper_rifle_dropped.emit()
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item("SniperRifle")
	AbilityCelebration.celebrate("Sniper Rifle", "Precision long-range firepower!")
