# scripts/bosses/the_pipe_bandit.gd
# The Pipe Bandit — Restroom Block boss.
# Drops drainage map on defeat.
extends "res://scripts/enemy/boss_enemy.gd"
class_name ThePipeBandit

signal pipe_bandit_defeated


func _ready() -> void:
	boss_name = "The Pipe Bandit"
	total_phases = 2
	phase_health = [18, 18]
	detection_range = 160.0
	attack_range = 36.0
	move_speed = 65.0
	damage = 3
	super._ready()
	self.modulate = Color(0.7, 0.35, 0.15)


func _phase_one_behavior(_player: Node2D) -> void:
	# Pipe swing attacks, water splash hazards
	pass


func _phase_two_behavior(_player: Node2D) -> void:
	# Floods arena sections, forces platforming
	pass


func _on_defeated() -> void:
	pipe_bandit_defeated.emit()
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("give_item_drainage_map")
