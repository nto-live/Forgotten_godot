class_name BossController
extends CharacterBody2D
## Base class for boss encounters with phase-based behavior.
## Each phase has its own EnemyPattern defining attack timing and movement.

signal phase_changed(phase_index: int)
signal boss_defeated

@export var boss_name: String = "Boss"
@export var max_hp: int = 60
@export var phases: Array[EnemyPattern] = []

var current_hp: int
var current_phase: int = 0
var _phase_thresholds: Array[float] = []
var _is_defeated := false


func _ready() -> void:
	current_hp = max_hp
	add_to_group("bosses")
	_calculate_phase_thresholds()

	# Show boss health bar
	var boss_bar := get_tree().get_first_node_in_group("boss_health_bar")
	if boss_bar and boss_bar is BossHealthBar:
		boss_bar.show_boss(boss_name, max_hp, phases.size())


func _calculate_phase_thresholds() -> void:
	# Evenly distribute phase transitions across HP.
	# e.g. 3 phases -> transitions at 66% and 33% HP.
	_phase_thresholds.clear()
	if phases.size() <= 1:
		return
	for i in range(1, phases.size()):
		var threshold := 1.0 - (float(i) / float(phases.size()))
		_phase_thresholds.append(threshold)


func take_damage(amount: int) -> void:
	if _is_defeated:
		return

	current_hp = maxi(current_hp - amount, 0)

	# Update boss health bar
	var boss_bar := get_tree().get_first_node_in_group("boss_health_bar")
	if boss_bar and boss_bar is BossHealthBar:
		boss_bar.update_health(current_hp)

	# Check phase transitions
	_check_phase_transition()

	if current_hp <= 0:
		_on_defeated()


func _check_phase_transition() -> void:
	var hp_ratio := float(current_hp) / float(max_hp)
	for i in range(_phase_thresholds.size()):
		if hp_ratio <= _phase_thresholds[i] and current_phase <= i:
			enter_phase(i + 1)
			break


func enter_phase(index: int) -> void:
	if index == current_phase:
		return
	current_phase = index
	phase_changed.emit(current_phase)
	_on_phase_entered(current_phase)


## Returns the EnemyPattern for the current phase, or null if none defined.
func get_current_pattern() -> EnemyPattern:
	if current_phase < phases.size():
		return phases[current_phase]
	return null


## Override in subclasses for phase-specific setup (new attacks, speed changes, etc.)
func _on_phase_entered(_phase_index: int) -> void:
	pass


func _on_defeated() -> void:
	_is_defeated = true
	boss_defeated.emit()

	# Hide boss health bar
	var boss_bar := get_tree().get_first_node_in_group("boss_health_bar")
	if boss_bar and boss_bar is BossHealthBar:
		boss_bar.hide_boss()

	# Register defeat with LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.has_method("mark_boss_defeated"):
		var stage_id: String = leg_mgr.current_leg_id if not leg_mgr.current_leg_id.is_empty() else ""
		if not stage_id.is_empty():
			leg_mgr.mark_boss_defeated(stage_id)
