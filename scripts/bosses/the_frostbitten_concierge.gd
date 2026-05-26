# scripts/bosses/the_frostbitten_concierge.gd
# The Frostbitten Concierge — Lodge boss (Cathedral multi-floor).
# Drops Lodge Spare Battery on defeat.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheFrostbittenConcierge

signal battery_dropped

@export var ice_key_damage: int = 2
@export var bell_ring_stun_duration: float = 1.5
@export var bell_ring_cooldown: float = 6.0

var bell_ring_timer: float = 0.0


func _ready() -> void:
	boss_name = "The Frostbitten Concierge"
	total_phases = 3
	phase_health = [10, 12, 15]
	detection_range = 100.0
	attack_range = 28.0
	move_speed = 45.0
	damage = 2
	super._ready()
	self.modulate = Color(0.6, 0.8, 1.0)


func _phase_one_behavior(player: Node2D) -> void:
	# Melee ice key attacks
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		_attack_player(player)
	elif dist <= detection_range:
		_move_toward_player(player)


func _phase_two_behavior(player: Node2D) -> void:
	# Adds bell ring stun attack
	if bell_ring_timer <= 0.0:
		_bell_ring_stun()
	_phase_one_behavior(player)


func _phase_three_behavior(player: Node2D) -> void:
	# Faster, more aggressive
	move_speed = 60.0
	bell_ring_cooldown = 4.0
	_phase_two_behavior(player)


func _bell_ring_stun() -> void:
	bell_ring_timer = bell_ring_cooldown
	# Stun player briefly
	pass


func _process(delta: float) -> void:
	super._process(delta)
	if bell_ring_timer > 0.0:
		bell_ring_timer -= delta


func _on_defeated() -> void:
	battery_dropped.emit()
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item("LodgeSpareBattery")
