# scripts/vehicle/bullet_projectile.gd
# BulletProjectile — A straight-line projectile fired by the machine gun.
class_name BulletProjectile
extends Node2D

## Damage dealt on hit.
var damage: float = 5.0

## Travel speed in pixels per second.
var speed: float = 600.0

## Direction of travel (normalized).
var direction: Vector2 = Vector2.RIGHT

## Lifetime before self-destruct.
var lifetime: float = 2.0

## Internal age tracker.
var _age: float = 0.0

## Hit detection radius.
const HIT_RADIUS := 8.0

## Bullet visual size.
const BULLET_LENGTH := 8.0


func _draw() -> void:
	# Simple bullet visual: small yellow line
	draw_line(Vector2(-BULLET_LENGTH * 0.5, 0), Vector2(BULLET_LENGTH * 0.5, 0), Color(1.0, 0.9, 0.3), 2.0)


func _process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		queue_free()
		return

	# Move in direction
	global_position += direction * speed * delta

	# Check for enemy hits
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	for enemy: Node in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to((enemy as Node2D).global_position)
		if dist <= HIT_RADIUS:
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage)
			queue_free()
			return
