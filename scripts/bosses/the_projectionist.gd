# scripts/bosses/the_projectionist.gd
# The Projectionist — Sub-boss inside Projection Booth POI.
# Drops lost film reel and arms country_road_managers_daughter encounter.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheProjectionist

signal projectionist_defeated


func _ready() -> void:
	boss_name = "The Projectionist"
	total_phases = 2
	phase_health = [20, 20]
	detection_range = 200.0
	attack_range = 120.0
	move_speed = 50.0
	damage = 3
	super._ready()
	self.modulate = Color(1.0, 1.0, 0.3)


func _phase_one_behavior(_player: Node2D) -> void:
	# Film strip whip attacks
	pass


func _phase_two_behavior(_player: Node2D) -> void:
	# Projector beam sweeps
	pass


func _on_defeated() -> void:
	projectionist_defeated.emit()
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("give_item_lost_film_reel")
		dialogue_mgr.apply_effect("arm_country_road_managers_daughter")
