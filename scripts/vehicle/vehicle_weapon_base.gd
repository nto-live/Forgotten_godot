# scripts/vehicle/vehicle_weapon_base.gd
# VehicleWeaponBase — base class for automatic vehicle weapons.
# Subclasses implement specific projectile behavior.
class_name VehicleWeaponBase
extends Node2D

## Base damage per hit.
@export var damage: float = 10.0

## Shots per second.
@export var fire_rate: float = 1.0

## Maximum targeting range in pixels.
@export var weapon_range: float = 300.0

## Whether this weapon automatically targets enemies.
@export var auto_target: bool = true

## Reference to the owning vehicle.
var vehicle: VehicleBase = null

## Internal cooldown tracker.
var _cooldown_timer: float = 0.0


func _ready() -> void:
	# Try to find the parent vehicle
	var parent := get_parent()
	while parent and not parent is VehicleBase:
		parent = parent.get_parent()
	if parent is VehicleBase:
		vehicle = parent as VehicleBase


func _process(delta: float) -> void:
	if _cooldown_timer > 0.0:
		_cooldown_timer -= delta

	if not vehicle or not vehicle.is_occupied:
		return

	if auto_target and can_fire():
		var target := find_target()
		if target:
			fire(target)


## Returns true if the weapon can fire (cooldown elapsed).
func can_fire() -> bool:
	return _cooldown_timer <= 0.0


## Find the nearest valid target within range.
func find_target() -> Node2D:
	var best_target: Node2D = null
	var best_dist := weapon_range

	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	for enemy: Node in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to((enemy as Node2D).global_position)
		if dist < best_dist:
			best_dist = dist
			best_target = enemy as Node2D

	return best_target


## Fire at the given target. Override in subclasses for specific projectile behavior.
func fire(target: Node2D = null) -> void:
	if not can_fire():
		return
	_cooldown_timer = 1.0 / fire_rate
	_spawn_projectile(target)


## Override in subclasses to spawn the appropriate projectile.
func _spawn_projectile(_target: Node2D) -> void:
	pass


## Returns the effective damage accounting for vehicle weapon upgrades.
func get_effective_damage() -> float:
	if vehicle:
		return damage * vehicle.get_weapon_damage_multiplier()
	return damage
