# scripts/vehicle/bandit_chase_manager.gd
# BanditChaseManager — Spawns bandit vehicles during overworld driving.
# Infinite wave spawning with difficulty scaling by region.
class_name BanditChaseManager
extends Node2D

## Minimum time between bandit spawns (seconds).
@export var spawn_interval_min: float = 4.0

## Maximum time between bandit spawns (seconds).
@export var spawn_interval_max: float = 8.0

## Maximum number of active bandits at once.
@export var max_active_bandits: int = 4

## Spawn distance from the player vehicle.
@export var spawn_distance: float = 400.0

## Base bandit speed.
@export var bandit_base_speed: float = 200.0

## Base bandit damage on ram.
@export var bandit_ram_damage: float = 10.0

## Whether chasing is currently active.
var is_active: bool = false

## Reference to the player's vehicle.
var player_vehicle: VehicleBase = null

## Currently active bandit nodes.
var _active_bandits: Array[Node2D] = []

## Spawn timer.
var _spawn_timer: float = 0.0

## Current difficulty multiplier (scales with region).
var _difficulty: float = 1.0

## Possible bandit behaviors.
enum BanditBehavior { RAM, SHOOT, FLANK }


func _ready() -> void:
	_reset_spawn_timer()


func _process(delta: float) -> void:
	if not is_active or not player_vehicle or not player_vehicle.is_occupied:
		return

	# Update spawn timer
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_try_spawn_bandit()
		_reset_spawn_timer()

	# Update active bandits
	_update_bandits(delta)

	# Clean up dead bandits
	_cleanup_bandits()


## Start the chase sequence.
func start_chase(vehicle: VehicleBase) -> void:
	player_vehicle = vehicle
	is_active = true
	_update_difficulty()
	_reset_spawn_timer()


## Stop the chase sequence and despawn all bandits.
func stop_chase() -> void:
	is_active = false
	for bandit in _active_bandits:
		if is_instance_valid(bandit):
			bandit.queue_free()
	_active_bandits.clear()


## Update difficulty based on current region.
func _update_difficulty() -> void:
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and "current_region_id" in region_mgr:
		match region_mgr.current_region_id:
			"city_center":
				_difficulty = 1.0
			"industrial":
				_difficulty = 1.3
			"wasteland":
				_difficulty = 1.6
			"country_road":
				_difficulty = 1.2
			_:
				_difficulty = 1.0
	else:
		_difficulty = 1.0


## Try to spawn a new bandit if under the limit.
func _try_spawn_bandit() -> void:
	if _active_bandits.size() >= max_active_bandits:
		return

	var bandit := _create_bandit()
	_active_bandits.append(bandit)
	get_tree().current_scene.add_child(bandit)


## Create a bandit node with random behavior.
func _create_bandit() -> Node2D:
	var bandit := CharacterBody2D.new()
	bandit.add_to_group("enemies")
	bandit.add_to_group("bandits")

	# Random spawn position around the player
	var angle := randf() * TAU
	var spawn_pos := player_vehicle.global_position + Vector2.RIGHT.rotated(angle) * spawn_distance
	bandit.global_position = spawn_pos

	# Assign random behavior
	var behaviors := [BanditBehavior.RAM, BanditBehavior.SHOOT, BanditBehavior.FLANK]
	var behavior: BanditBehavior = behaviors[randi() % behaviors.size()]
	bandit.set_meta("behavior", behavior)
	bandit.set_meta("speed", bandit_base_speed * _difficulty)
	bandit.set_meta("hp", 30.0 * _difficulty)
	bandit.set_meta("damage", bandit_ram_damage * _difficulty)
	bandit.set_meta("shoot_timer", 0.0)

	# Simple visual
	var sprite := Sprite2D.new()
	bandit.add_child(sprite)

	# Draw a colored rectangle as placeholder
	var canvas := Node2D.new()
	canvas.set_script(_create_bandit_visual_script())
	bandit.add_child(canvas)

	return bandit


## Update all active bandits based on their behavior.
func _update_bandits(delta: float) -> void:
	for bandit: Node2D in _active_bandits:
		if not is_instance_valid(bandit) or not bandit is CharacterBody2D:
			continue

		var cb := bandit as CharacterBody2D
		var behavior: BanditBehavior = cb.get_meta("behavior", BanditBehavior.RAM)
		var spd: float = cb.get_meta("speed", bandit_base_speed)
		var target_pos := player_vehicle.global_position

		match behavior:
			BanditBehavior.RAM:
				# Drive directly toward the player
				var dir := (target_pos - cb.global_position).normalized()
				cb.velocity = dir * spd
				cb.move_and_slide()
				_check_ram_collision(cb)

			BanditBehavior.SHOOT:
				# Maintain distance and shoot
				var dist := cb.global_position.distance_to(target_pos)
				var dir := (target_pos - cb.global_position).normalized()
				if dist > 200.0:
					cb.velocity = dir * spd * 0.7
				elif dist < 120.0:
					cb.velocity = -dir * spd * 0.5
				else:
					cb.velocity = dir.rotated(PI * 0.5) * spd * 0.3
				cb.move_and_slide()
				_try_bandit_shoot(cb, delta)

			BanditBehavior.FLANK:
				# Circle around the player
				var dir := (target_pos - cb.global_position).normalized()
				var flank_dir := dir.rotated(PI * 0.4)
				var dist := cb.global_position.distance_to(target_pos)
				if dist > 250.0:
					cb.velocity = dir * spd
				else:
					cb.velocity = flank_dir * spd * 0.8
				cb.move_and_slide()
				_check_ram_collision(cb)

		# Face movement direction
		if cb.velocity.length() > 10.0:
			cb.rotation = cb.velocity.angle()


## Check if a ramming bandit hit the player vehicle.
func _check_ram_collision(bandit: CharacterBody2D) -> void:
	var dist := bandit.global_position.distance_to(player_vehicle.global_position)
	if dist <= 32.0:
		var dmg: float = bandit.get_meta("damage", bandit_ram_damage)
		player_vehicle.apply_damage(dmg)
		# Bandit takes damage too
		var hp: float = bandit.get_meta("hp", 30.0)
		hp -= 15.0
		bandit.set_meta("hp", hp)
		if hp <= 0.0:
			bandit.queue_free()
		# Knockback bandit
		var away := (bandit.global_position - player_vehicle.global_position).normalized()
		bandit.global_position += away * 40.0


## Try to make a shooting bandit fire at the player.
func _try_bandit_shoot(bandit: CharacterBody2D, delta: float) -> void:
	var timer: float = bandit.get_meta("shoot_timer", 0.0)
	timer -= delta
	if timer <= 0.0:
		timer = 1.5 / _difficulty
		_spawn_bandit_bullet(bandit)
	bandit.set_meta("shoot_timer", timer)


## Spawn a bullet from a bandit toward the player.
func _spawn_bandit_bullet(bandit: CharacterBody2D) -> void:
	var bullet := Node2D.new()
	bullet.add_to_group("enemy_projectiles")
	bullet.global_position = bandit.global_position

	var dir := (player_vehicle.global_position - bandit.global_position).normalized()
	bullet.set_meta("direction", dir)
	bullet.set_meta("speed", 400.0)
	bullet.set_meta("damage", 5.0 * _difficulty)
	bullet.set_meta("age", 0.0)
	bullet.set_script(_create_bandit_bullet_script())

	get_tree().current_scene.add_child(bullet)


## Clean up destroyed bandits from the active list.
func _cleanup_bandits() -> void:
	_active_bandits = _active_bandits.filter(func(b): return is_instance_valid(b))


## Reset the spawn timer to a random interval.
func _reset_spawn_timer() -> void:
	_spawn_timer = randf_range(spawn_interval_min, spawn_interval_max) / _difficulty


func _create_bandit_visual_script() -> GDScript:
	var script := GDScript.new()
	script.source_code = """extends Node2D

func _draw() -> void:
	# Simple red car shape
	draw_rect(Rect2(-16, -10, 32, 20), Color(0.7, 0.1, 0.1))
	draw_rect(Rect2(-12, -8, 24, 16), Color(0.5, 0.05, 0.05))
"""
	script.reload()
	return script


func _create_bandit_bullet_script() -> GDScript:
	var script := GDScript.new()
	script.source_code = """extends Node2D

func _process(delta: float) -> void:
	var age: float = get_meta(\"age\", 0.0)
	age += delta
	set_meta(\"age\", age)
	if age > 3.0:
		queue_free()
		return
	var dir: Vector2 = get_meta(\"direction\", Vector2.RIGHT)
	var spd: float = get_meta(\"speed\", 400.0)
	global_position += dir * spd * delta
	queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 3.0, Color(1.0, 0.3, 0.1))
"""
	script.reload()
	return script
