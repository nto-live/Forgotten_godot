# scripts/bosses/the_reel_king.gd
# The Reel King — Drive-In Theater region boss with 3 phases.
# Phase 1 (HP 100-66%): Throws projector reels in arcing patterns, 3 per volley.
# Phase 2 (HP 66-33%): Summons audience-member minions, 2 active at a time.
# Phase 3 (HP 33-0%): Combines reels and minion summons; minion cap raised to 4.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheReelKing

signal phase_changed_reel_king(phase: int)
signal reel_king_defeated

@export var reel_scene: PackedScene
@export var minion_scene: PackedScene
@export var reel_volley_count: int = 3
@export var reel_cycle_time: float = 2.0
@export var minion_cap_phase_2: int = 2
@export var minion_cap_phase_3: int = 4

var active_minions: Array = []
var reel_timer: float = 0.0


func _ready() -> void:
	boss_name = "The Reel King"
	total_phases = 3
	phase_health = [30, 30, 30]
	detection_range = 300.0
	attack_range = 200.0
	move_speed = 40.0
	damage = 5
	super._ready()
	self.modulate = Color(0.9, 0.2, 0.6)


func _process(delta: float) -> void:
	super._process(delta)
	if reel_timer > 0.0:
		reel_timer -= delta


func _on_hp_changed(_old: int, new_hp: int) -> void:
	var total_hp: int = phase_health[0] + phase_health[1] + phase_health[2]
	var phase_2_threshold: int = roundi(total_hp * 0.66)
	var phase_3_threshold: int = roundi(total_hp * 0.33)

	if new_hp <= phase_3_threshold and current_phase < 3:
		_enter_phase(3)
	elif new_hp <= phase_2_threshold and current_phase < 2:
		_enter_phase(2)


func _enter_phase(phase: int) -> void:
	current_phase = phase
	phase_changed_reel_king.emit(phase)


func _phase_one_behavior(_player: Node2D) -> void:
	# Throws projector reels in arcing patterns
	if reel_timer <= 0.0:
		_spawn_reel_volley()
		reel_timer = reel_cycle_time


func _phase_two_behavior(_player: Node2D) -> void:
	# Summons audience-member minions
	_clean_dead_minions()
	if active_minions.size() < minion_cap_phase_2:
		_summon_audience_minion()


func _phase_three_behavior(_player: Node2D) -> void:
	# Combines reels and minion summons
	if reel_timer <= 0.0:
		_spawn_reel_volley()
		reel_timer = reel_cycle_time
	_clean_dead_minions()
	if active_minions.size() < minion_cap_phase_3:
		_summon_audience_minion()


func _spawn_reel_volley() -> void:
	if not reel_scene:
		return
	for i in range(reel_volley_count):
		var reel = reel_scene.instantiate()
		reel.position = global_position
		reel.rotation = (TAU / reel_volley_count) * i
		get_parent().add_child(reel)


func _summon_audience_minion() -> void:
	if not minion_scene:
		return
	var minion = minion_scene.instantiate()
	var spawn_offset := Vector2(randf_range(-80, 80), randf_range(-60, 60))
	minion.position = global_position + spawn_offset
	get_parent().add_child(minion)
	active_minions.append(minion)


func _clean_dead_minions() -> void:
	active_minions = active_minions.filter(func(m): return is_instance_valid(m) and not m.is_queued_for_deletion())


func _on_defeated() -> void:
	reel_king_defeated.emit()
	# Clean up remaining minions
	for minion in active_minions:
		if is_instance_valid(minion):
			minion.queue_free()
	active_minions.clear()
	# Apply reward effects
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("set_region_threat_white_drive_in_theater")
	# Notify region state for spotlight disable + cadillac swap
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("set_flag"):
		game_mgr.set_flag("reel_king_alive", false)
	if game_mgr and game_mgr.has_signal("region_state_changed"):
		game_mgr.region_state_changed.emit()
