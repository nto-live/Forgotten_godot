# scripts/vehicle/homing_missile.gd
# HomingMissile — Vehicle weapon that fires tracking missiles at enemies.
class_name HomingMissile
extends VehicleWeaponBase

## Turning speed of the missile in radians per second.
@export var missile_turn_speed: float = 3.0

## Missile travel speed in pixels per second.
@export var missile_speed: float = 350.0

## Explosion radius for area damage.
@export var explosion_radius: float = 48.0

## Missile lifetime before self-destruct (seconds).
@export var missile_lifetime: float = 4.0


func _ready() -> void:
	super._ready()
	# Homing missiles have slower fire rate but high damage
	if damage == 10.0:
		damage = 30.0
	if fire_rate == 1.0:
		fire_rate = 0.5


## Spawn a homing missile projectile toward the target.
func _spawn_projectile(target: Node2D) -> void:
	if not target or not is_instance_valid(target):
		return

	var missile := MissileProjectile.new()
	missile.target = target
	missile.damage = get_effective_damage()
	missile.speed = missile_speed
	missile.turn_speed = missile_turn_speed
	missile.explosion_radius = explosion_radius
	missile.lifetime = missile_lifetime
	missile.global_position = global_position

	# Point missile toward target initially
	var dir := (target.global_position - global_position).normalized()
	missile.rotation = dir.angle()

	get_tree().current_scene.add_child(missile)
