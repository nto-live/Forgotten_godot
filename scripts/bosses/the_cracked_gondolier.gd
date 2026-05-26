# scripts/bosses/the_cracked_gondolier.gd
# The Cracked Gondolier — Gondola Graveyard boss (Sewer narrow).
# Drops Lift Cable generator part on defeat.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheCrackedGondolier

signal generator_part_dropped

@export var oar_swing_damage: int = 3
@export var cable_whip_range: float = 80.0
@export var cable_whip_cooldown: float = 4.0

var cable_whip_timer: float = 0.0


func _ready() -> void:
	boss_name = "The Cracked Gondolier"
	total_phases = 3
	phase_health = [12, 14, 16]
	detection_range = 120.0
	attack_range = 36.0
	move_speed = 48.0
	damage = 3
	super._ready()
	self.modulate = Color(0.5, 0.2, 0.6)


func _phase_one_behavior(player: Node2D) -> void:
	# Oar swing melee attacks
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		_attack_player(player)
	elif dist <= detection_range:
		_move_toward_player(player)


func _phase_two_behavior(player: Node2D) -> void:
	# Adds cable whip ranged attack
	var dist := global_position.distance_to(player.global_position)
	if dist <= cable_whip_range and cable_whip_timer <= 0.0:
		_cable_whip(player)
	else:
		_phase_one_behavior(player)


func _phase_three_behavior(player: Node2D) -> void:
	# Enraged — faster, shorter cooldowns
	move_speed = 65.0
	cable_whip_cooldown = 2.5
	_phase_two_behavior(player)


func _cable_whip(_player: Node2D) -> void:
	cable_whip_timer = cable_whip_cooldown
	# Ranged cable whip attack
	pass


func _process(delta: float) -> void:
	super._process(delta)
	if cable_whip_timer > 0.0:
		cable_whip_timer -= delta


func _on_defeated() -> void:
	generator_part_dropped.emit()
	# Mark encounter resolved so Cable Whisperer can give the part
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved("cracked_gondolier")
