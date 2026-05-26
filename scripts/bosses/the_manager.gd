# scripts/bosses/the_manager.gd
# The Manager — Concession Stand boss.
# Phase 2 gated by encounter_resolved_country_road_managers_daughter flag.
# Without the flag, retreats at 50% HP. With it, full Phase 2 plays.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheManager

signal manager_defeated
signal manager_retreated

@export var retreat_threshold: float = 0.5

var phase_2_unlocked: bool = false


func _ready() -> void:
	boss_name = "The Manager"
	total_phases = 2
	phase_health = [25, 25]
	detection_range = 250.0
	attack_range = 150.0
	move_speed = 60.0
	damage = 4
	_check_phase_2_gate()
	super._ready()
	self.modulate = Color(0.4, 0.4, 0.45)


func _check_phase_2_gate() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("get_flag"):
		phase_2_unlocked = game_mgr.get_flag("encounter_resolved_country_road_managers_daughter", false)


func _on_hp_changed(_old: int, new_hp: int) -> void:
	var total_hp: int = phase_health[0] + phase_health[1]
	var threshold_hp: int = roundi(total_hp * retreat_threshold)
	if not phase_2_unlocked and new_hp <= threshold_hp:
		_retreat()


func _retreat() -> void:
	manager_retreated.emit()
	# Manager retreats — POI completes early without full reward
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("the_manager_retreat")


func _phase_one_behavior(_player: Node2D) -> void:
	# Standard melee/ranged attacks
	pass


func _phase_two_behavior(_player: Node2D) -> void:
	# Enhanced moveset only available when managers_daughter resolved
	pass


func _on_defeated() -> void:
	manager_defeated.emit()
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("give_item_drive_in_master_key")
