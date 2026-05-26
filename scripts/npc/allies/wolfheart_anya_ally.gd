# scripts/npc/allies/wolfheart_anya_ally.gd
# Wolfheart Anya — Ally Combat Script
# Wolf companion attacks: summons a wolf that attacks enemies independently.
class_name WolfheartAnyaAlly
extends "res://scripts/npc/ally_npc.gd"

## Wolf companion damage per attack.
@export var wolf_damage: float = 12.0

## Wolf attack cooldown (independent of Anya's cooldown).
@export var wolf_attack_cooldown: float = 1.2

## Wolf attack range.
@export var wolf_attack_range: float = 40.0

## Internal wolf state.
var _wolf_target: Node2D = null
var _wolf_attack_timer: float = 0.0
var _wolf_offset: Vector2 = Vector2(20, -10)


func _ready() -> void:
	npc_id = "wolfheart_anya"
	npc_name = "Wolfheart Anya"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — Anya herself (ranged support)
	ally_health = 85.0
	ally_max_health = 85.0
	ally_damage = 10.0  # Anya's own ranged attack
	ally_attack_range = 100.0
	ally_attack_cooldown = 2.0

	follow_distance = 48.0
	follow_speed = 145.0

	super._ready()


func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	if not follow_player or _is_downed:
		return
	# Process wolf companion independently
	_wolf_attack_timer = max(0.0, _wolf_attack_timer - delta)
	_process_wolf_combat()


## Override assist_in_combat for Anya + wolf dual attack.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_perform_attack()
			_attack_timer = ally_attack_cooldown


func _process_wolf_combat() -> void:
	_find_wolf_target()
	if _wolf_target and is_instance_valid(_wolf_target):
		var wolf_pos := global_position + _wolf_offset
		var dist := wolf_pos.distance_to(_wolf_target.global_position)
		if dist <= wolf_attack_range and _wolf_attack_timer <= 0.0:
			_wolf_attack()
			_wolf_attack_timer = wolf_attack_cooldown


func _find_wolf_target() -> void:
	# Wolf targets nearest enemy to its position
	var wolf_pos := global_position + _wolf_offset
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_dist := INF

	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := wolf_pos.distance_to(enemy.global_position)
		if dist < nearest_dist:
			nearest = enemy
			nearest_dist = dist

	_wolf_target = nearest


func _wolf_attack() -> void:
	if _wolf_target and is_instance_valid(_wolf_target) and _wolf_target.has_method("take_damage"):
		_wolf_target.take_damage(wolf_damage)
