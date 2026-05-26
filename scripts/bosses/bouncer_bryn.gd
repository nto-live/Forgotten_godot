# scripts/bosses/bouncer_bryn.gd
# Bouncer Bryn — Ticket Gatehouse boss.
# Drops ticket stubs (50) on defeat.
extends "res://scripts/enemy/boss_enemy.gd"
class_name BouncerBryn

signal bouncer_bryn_defeated

@export var ticket_stub_reward: int = 50


func _ready() -> void:
	boss_name = "Bouncer Bryn"
	total_phases = 2
	phase_health = [20, 15]
	detection_range = 180.0
	attack_range = 40.0
	move_speed = 70.0
	damage = 4
	super._ready()
	self.modulate = Color(0.8, 0.2, 0.2)


func _phase_one_behavior(_player: Node2D) -> void:
	# Heavy melee swings, slow but powerful
	pass


func _phase_two_behavior(_player: Node2D) -> void:
	# Faster combo attacks, charges at player
	pass


func _on_defeated() -> void:
	bouncer_bryn_defeated.emit()
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("give_currency_ticket_stubs_50")
	# Give ticket stubs directly
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_ticket_stubs"):
		player_stats.add_ticket_stubs(ticket_stub_reward)
