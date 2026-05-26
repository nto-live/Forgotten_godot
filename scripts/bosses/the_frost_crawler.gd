# scripts/bosses/the_frost_crawler.gd
# The Frost Crawler — Crevasse mid-boss.
# Defeat enables second-step Lila rescue and drops Warmth Amulet.
extends "res://scripts/enemy/boss_enemy.gd"
class_name TheFrostCrawler

signal crawler_defeated
signal warmth_amulet_dropped

@export var ice_spit_damage: int = 2
@export var burrow_cooldown: float = 5.0
@export var ice_spit_cooldown: float = 3.0

var burrow_timer: float = 0.0
var ice_spit_timer: float = 0.0
var is_burrowed: bool = false


func _ready() -> void:
	boss_name = "The Frost Crawler"
	total_phases = 2
	phase_health = [15, 20]
	detection_range = 140.0
	attack_range = 24.0
	move_speed = 55.0
	damage = 2
	super._ready()
	self.modulate = Color(0.3, 0.9, 0.9)


func _phase_one_behavior(player: Node2D) -> void:
	if is_burrowed:
		return
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		_attack_player(player)
	elif dist <= 80.0 and ice_spit_timer <= 0.0:
		_ice_spit(player)
	elif dist <= detection_range:
		_move_toward_player(player)


func _phase_two_behavior(player: Node2D) -> void:
	# Adds burrowing mechanic
	if burrow_timer <= 0.0 and not is_burrowed:
		_burrow()
	elif not is_burrowed:
		_phase_one_behavior(player)


func _ice_spit(_player: Node2D) -> void:
	ice_spit_timer = ice_spit_cooldown
	# Ranged ice projectile
	pass


func _burrow() -> void:
	is_burrowed = true
	burrow_timer = burrow_cooldown
	visible = false
	# Emerge after delay
	var timer := get_tree().create_timer(2.0)
	timer.timeout.connect(_emerge)


func _emerge() -> void:
	is_burrowed = false
	visible = true


func _process(delta: float) -> void:
	super._process(delta)
	if burrow_timer > 0.0:
		burrow_timer -= delta
	if ice_spit_timer > 0.0:
		ice_spit_timer -= delta


func _on_defeated() -> void:
	crawler_defeated.emit()
	warmth_amulet_dropped.emit()
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item("WarmthAmulet")
	# Mark frost crawler resolved for Lila rescue
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved("frost_crawler")
	# Arm Lila rescue
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("apply_effect"):
		dialogue_mgr.apply_effect("arm_crevasse_lila_rescue")
