# scripts/bosses/the_avalanche.gd
# The Avalanche — Broken Ski Slope region boss with 3 phases.
# Phase 1: Rolling snow walls force lateral dodging.
# Phase 2: Vortex spawns ice elementals; killing all staggers boss.
# Phase 3: Exposes single weak core; talisman pulses on HUD.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheAvalanche

signal phase_changed_avalanche(phase: int)
signal avalanche_defeated
signal talisman_charge_consumed

@export var snow_wall_speed: float = 120.0
@export var elemental_spawn_interval: float = 4.0
@export var weak_core_hit_count: int = 5

var talisman_shield_active: bool = true
var elementals_alive: int = 0
var core_hits_taken: int = 0
var core_exposed: bool = false
var elemental_timer: float = 0.0


func _ready() -> void:
	boss_name = "The Avalanche"
	total_phases = 3
	phase_health = [20, 25, 30]
	detection_range = 300.0
	attack_range = 200.0
	move_speed = 0.0  # Stationary boss
	damage = 5
	super._ready()
	self.modulate = Color(0.5, 0.7, 1.0)


func _phase_one_behavior(_player: Node2D) -> void:
	# Rolling snow walls — handled by spawned wall nodes
	_spawn_snow_wall()


func _phase_two_behavior(_player: Node2D) -> void:
	# Vortex spawns ice elementals on timer
	if elementals_alive <= 0:
		_stagger_boss()
	else:
		_spawn_ice_elementals()


func _phase_three_behavior(_player: Node2D) -> void:
	# Expose weak core
	if not core_exposed:
		expose_weak_core()


func _spawn_snow_wall() -> void:
	# Spawn lateral snow wall hazard
	pass


func spawn_ice_elementals() -> void:
	elementals_alive += 1
	# Instantiate ice elemental enemy
	pass


func _spawn_ice_elementals() -> void:
	if elemental_timer <= 0.0:
		elemental_timer = elemental_spawn_interval
		spawn_ice_elementals()


func _stagger_boss() -> void:
	# Open damage window
	pass


func expose_weak_core() -> void:
	core_exposed = true
	# Visual indicator for weak point


func consume_talisman_shield() -> void:
	if talisman_shield_active:
		talisman_shield_active = false
		talisman_charge_consumed.emit()


func _on_player_hit_core() -> void:
	core_hits_taken += 1
	if core_hits_taken >= weak_core_hit_count:
		_on_defeated()


func _on_phase_change(new_phase: int) -> void:
	super._on_phase_change(new_phase)
	phase_changed_avalanche.emit(new_phase)
	elementals_alive = 0
	core_exposed = false
	core_hits_taken = 0


func _on_defeated() -> void:
	avalanche_defeated.emit()
	# Set region threat to white
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("set_region_threat_white_broken_ski_slope")
		dialogue_mgr.apply_effect("quest_start_pine_wall")
	# Consume talisman
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("remove_item"):
		player_stats.remove_item("AvalancheTalisman")


func _process(delta: float) -> void:
	super._process(delta)
	if elemental_timer > 0.0:
		elemental_timer -= delta


func on_elemental_killed() -> void:
	elementals_alive = maxi(0, elementals_alive - 1)
