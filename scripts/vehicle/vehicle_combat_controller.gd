# scripts/vehicle/vehicle_combat_controller.gd
# VehicleCombatController — Handles singing ability use from inside a vehicle.
# Singing attacks emanate from the vehicle position.
# Defensive singing detects and destroys incoming projectiles in range.
class_name VehicleCombatController
extends Node2D

## Reference to the vehicle this controller is attached to.
@export var vehicle: VehicleBase = null

## Range for defensive singing (destroy incoming projectiles).
@export var defensive_range: float = 96.0

## Singing attack range.
@export var attack_range: float = 128.0

## Singing attack damage.
@export var singing_damage: float = 15.0

## Cooldown between singing attacks (seconds).
@export var singing_cooldown: float = 0.8

## Input action for singing attack.
@export var sing_action: String = "attack"

## Input action for defensive singing.
@export var defend_action: String = "defend"

## Internal cooldown tracker.
var _sing_cooldown_timer: float = 0.0

## Whether defensive singing is active.
var _defending: bool = false


func _ready() -> void:
	if not vehicle:
		var parent := get_parent()
		if parent is VehicleBase:
			vehicle = parent as VehicleBase


func _process(delta: float) -> void:
	if _sing_cooldown_timer > 0.0:
		_sing_cooldown_timer -= delta

	if not vehicle or not vehicle.is_occupied:
		_defending = false
		return

	# Singing attack input
	if Input.is_action_just_pressed(sing_action) and _sing_cooldown_timer <= 0.0:
		_perform_singing_attack()

	# Defensive singing input (hold to defend)
	_defending = Input.is_action_pressed(defend_action)
	if _defending:
		_perform_defensive_singing()


## Perform a singing attack — damages enemies in range around the vehicle.
func _perform_singing_attack() -> void:
	_sing_cooldown_timer = singing_cooldown

	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	for enemy: Node in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to((enemy as Node2D).global_position)
		if dist <= attack_range:
			if enemy.has_method("take_damage"):
				var dmg := singing_damage
				if vehicle:
					dmg *= vehicle.get_weapon_damage_multiplier()
				enemy.take_damage(dmg)

	# Notify AbilityManager if available
	var ability_mgr = get_node_or_null("/root/AbilityManager")
	if ability_mgr and ability_mgr.has_method("on_vehicle_sing"):
		ability_mgr.on_vehicle_sing(global_position, attack_range)


## Defensive singing — destroy incoming projectiles within range.
func _perform_defensive_singing() -> void:
	var projectiles: Array[Node] = get_tree().get_nodes_in_group("enemy_projectiles")
	for proj: Node in projectiles:
		if not is_instance_valid(proj) or not proj is Node2D:
			continue
		var dist := global_position.distance_to((proj as Node2D).global_position)
		if dist <= defensive_range:
			proj.queue_free()
