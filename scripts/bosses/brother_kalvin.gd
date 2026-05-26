# scripts/bosses/brother_kalvin.gd
# Brother Kalvin — Hermit Chapel boss and Talisman quest giver.
# Defeating him completes both arcs and triggers deathbed dialogue
# that explains the talisman's single-use shield.
extends "res://scripts/enemy/boss_enemy.gd"
class_name BrotherKalvin

signal talisman_granted
signal chapel_quest_complete

@export var holy_strike_damage: int = 3
@export var prayer_heal_amount: int = 5
@export var prayer_cooldown: float = 8.0

var prayer_timer: float = 0.0


func _ready() -> void:
	boss_name = "Brother Kalvin"
	total_phases = 3
	phase_health = [15, 18, 20]
	detection_range = 120.0
	attack_range = 32.0
	move_speed = 50.0
	damage = 3
	super._ready()
	self.modulate = Color(1.0, 0.85, 0.3)


func _phase_one_behavior(player: Node2D) -> void:
	# Melee holy strikes with occasional prayer heal
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		_holy_strike(player)
	elif dist <= detection_range:
		_move_toward_player(player)


func _phase_two_behavior(player: Node2D) -> void:
	# Adds prayer healing and faster attacks
	if prayer_timer <= 0.0 and float(current_health) / float(health) < 0.6:
		_prayer_heal()
	_phase_one_behavior(player)


func _phase_three_behavior(player: Node2D) -> void:
	# Enraged — faster, no more healing, desperate strikes
	move_speed = 70.0
	_phase_one_behavior(player)


func _holy_strike(player: Node2D) -> void:
	_attack_player(player)


func _prayer_heal() -> void:
	prayer_timer = prayer_cooldown
	current_health = mini(current_health + prayer_heal_amount, health)


func _process(delta: float) -> void:
	super._process(delta)
	if prayer_timer > 0.0:
		prayer_timer -= delta


func _on_phase_change(new_phase: int) -> void:
	super._on_phase_change(new_phase)


func _on_defeated() -> void:
	talisman_granted.emit()
	chapel_quest_complete.emit()
	# Grant Avalanche Talisman
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item("AvalancheTalisman")
	# Trigger deathbed dialogue
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("brother_kalvin_deathbed")
