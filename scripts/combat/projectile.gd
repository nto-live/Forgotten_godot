class_name Projectile
extends Area2D
## A projectile that travels in a direction and damages enemies on contact.

var direction := Vector2.RIGHT
var speed := 192.0
var damage := 1
var lifetime := 3.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += direction * speed * delta
	lifetime -= delta
	if lifetime <= 0:
		queue_free()


func setup(dir: Vector2, spd: float, dmg: int) -> void:
	direction = dir.normalized()
	speed = spd
	damage = dmg
	if dir.x < 0:
		scale.x = -1
	elif dir.y != 0 and dir.x == 0:
		rotation = atan2(dir.y, dir.x)


func _on_body_entered(body: Node2D) -> void:
	print("[Projectile] body_entered: %s (is EnemyBase: %s)" % [body.name, str(body is EnemyBase)])
	if body is EnemyBase:
		var knockback := direction * 50.0
		print("[Projectile] HIT enemy %s for %d damage" % [body.name, damage])
		body.take_damage(damage, knockback)
		queue_free()
	elif body.is_in_group("walls"):
		print("[Projectile] Hit wall, destroying")
		queue_free()
