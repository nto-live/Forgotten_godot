# scripts/vehicle/machine_gun.gd
# MachineGun — Vehicle weapon that fires rapid straight-line bullets.
class_name MachineGun
extends VehicleWeaponBase

## Bullet travel speed in pixels per second.
@export var bullet_speed: float = 600.0

## Bullet lifetime in seconds.
@export var bullet_lifetime: float = 2.0

## Whether to show muzzle flash effect.
@export var show_muzzle_flash: bool = true

## Muzzle flash duration.
var _muzzle_flash_timer: float = 0.0
const MUZZLE_FLASH_DURATION: float = 0.05


func _ready() -> void:
	super._ready()
	# Machine guns have high fire rate, low per-bullet damage
	if damage == 10.0:
		damage = 5.0
	if fire_rate == 1.0:
		fire_rate = 8.0


func _process(delta: float) -> void:
	super._process(delta)

	# Muzzle flash fade
	if _muzzle_flash_timer > 0.0:
		_muzzle_flash_timer -= delta
		queue_redraw()


func _draw() -> void:
	# Draw muzzle flash when firing
	if _muzzle_flash_timer > 0.0 and show_muzzle_flash:
		var flash_alpha := _muzzle_flash_timer / MUZZLE_FLASH_DURATION
		draw_circle(Vector2(8, 0), 6.0, Color(1.0, 0.9, 0.3, flash_alpha))
		draw_circle(Vector2(8, 0), 3.0, Color(1.0, 1.0, 1.0, flash_alpha))


## Spawn a bullet projectile toward the target.
func _spawn_projectile(target: Node2D) -> void:
	if not target or not is_instance_valid(target):
		return

	var bullet := BulletProjectile.new()
	bullet.damage = get_effective_damage()
	bullet.speed = bullet_speed
	bullet.lifetime = bullet_lifetime
	bullet.global_position = global_position

	# Fire toward target position
	var dir := (target.global_position - global_position).normalized()
	bullet.direction = dir
	bullet.rotation = dir.angle()

	get_tree().current_scene.add_child(bullet)

	# Trigger muzzle flash
	if show_muzzle_flash:
		_muzzle_flash_timer = MUZZLE_FLASH_DURATION
		queue_redraw()
