# scripts/vehicle/missile_projectile.gd
# MissileProjectile — A homing projectile that tracks a target and explodes on impact.
class_name MissileProjectile
extends Node2D

## The target to track.
var target: Node2D = null

## Damage dealt on impact.
var damage: float = 30.0

## Travel speed in pixels per second.
var speed: float = 350.0

## Turning speed in radians per second.
var turn_speed: float = 3.0

## Explosion radius for area damage.
var explosion_radius: float = 48.0

## Lifetime before self-destruct.
var lifetime: float = 4.0

## Internal age tracker.
var _age: float = 0.0

## Visual size of the missile sprite.
const MISSILE_SIZE := Vector2(12, 6)

## Hit detection radius.
const HIT_RADIUS := 16.0


func _ready() -> void:
	# Draw a simple missile shape
	queue_redraw()


func _draw() -> void:
	# Simple missile visual: elongated triangle
	var points := PackedVector2Array([
		Vector2(MISSILE_SIZE.x * 0.5, 0),
		Vector2(-MISSILE_SIZE.x * 0.5, -MISSILE_SIZE.y * 0.5),
		Vector2(-MISSILE_SIZE.x * 0.5, MISSILE_SIZE.y * 0.5),
	])
	draw_colored_polygon(points, Color(0.9, 0.3, 0.1))
	# Exhaust trail
	draw_circle(Vector2(-MISSILE_SIZE.x * 0.5, 0), 3.0, Color(1.0, 0.8, 0.2, 0.7))


func _process(delta: float) -> void:
	_age += delta
	if _age >= lifetime:
		_explode()
		return

	# Track target with turning
	if target and is_instance_valid(target):
		var desired_dir := (target.global_position - global_position).normalized()
		var desired_angle := desired_dir.angle()
		var angle_diff := wrapf(desired_angle - rotation, -PI, PI)
		var max_turn := turn_speed * delta
		rotation += clampf(angle_diff, -max_turn, max_turn)

		# Check if we hit the target
		var dist := global_position.distance_to(target.global_position)
		if dist <= HIT_RADIUS:
			_explode()
			return
	else:
		# Target lost — fly straight and expire
		pass

	# Move forward
	var direction := Vector2.RIGHT.rotated(rotation)
	global_position += direction * speed * delta

	queue_redraw()


## Explode: deal area damage and remove self.
func _explode() -> void:
	# Deal area damage to all enemies in explosion radius
	var enemies: Array[Node] = get_tree().get_nodes_in_group("enemies")
	for enemy: Node in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to((enemy as Node2D).global_position)
		if dist <= explosion_radius:
			if enemy.has_method("take_damage"):
				# Damage falls off with distance
				var falloff := 1.0 - (dist / explosion_radius)
				enemy.take_damage(damage * falloff)

	# Visual explosion flash
	_show_explosion()
	queue_free()


## Show a brief explosion visual.
func _show_explosion() -> void:
	var explosion := Node2D.new()
	explosion.global_position = global_position
	explosion.set_script(_create_explosion_script())
	get_tree().current_scene.add_child(explosion)


func _create_explosion_script() -> GDScript:
	# Inline explosion visual that fades out
	var script := GDScript.new()
	script.source_code = """extends Node2D

var _timer: float = 0.0
var radius: float = 32.0

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= 0.3:
		queue_free()
		return
	queue_redraw()

func _draw() -> void:
	var alpha := 1.0 - (_timer / 0.3)
	draw_circle(Vector2.ZERO, radius * (0.5 + _timer * 2.0), Color(1.0, 0.5, 0.0, alpha * 0.6))
	draw_circle(Vector2.ZERO, radius * 0.3, Color(1.0, 1.0, 0.5, alpha))
"""
	script.reload()
	return script
