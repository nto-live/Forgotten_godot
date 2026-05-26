# scripts/hazards/crow_swarm.gd
# Crow swarm hazard for the Country Road leg.
# A timed Node2D spawner that periodically sends dive-attacking crows at the player.
# Crows spawn in waves and dive toward the player's position.
class_name CrowSwarm
extends Node2D

signal wave_started
signal wave_ended

## Time between crow waves (seconds).
@export var wave_interval := 5.0
## Number of crows per wave.
@export var crows_per_wave := 3
## Damage each crow deals on contact.
@export var crow_damage := 1
## Dive speed of each crow.
@export var dive_speed := 200.0
## Spawn height offset above the player.
@export var spawn_height_offset := -200.0
## Horizontal spread for crow spawn positions.
@export var spawn_spread := 120.0

var _wave_timer := 0.0
var _active_crows: Array[Node2D] = []
var _is_active := true


func _ready() -> void:
	_wave_timer = wave_interval


func _physics_process(delta: float) -> void:
	if not _is_active:
		return

	_wave_timer -= delta
	if _wave_timer <= 0.0:
		_spawn_wave()
		_wave_timer = wave_interval

	# Update active crows
	_update_crows(delta)


func _spawn_wave() -> void:
	var player := _get_player()
	if player == null:
		return

	wave_started.emit()

	for i in range(crows_per_wave):
		var crow := _create_crow()
		var offset_x := (i - crows_per_wave / 2.0) * spawn_spread
		crow.global_position = Vector2(
			player.global_position.x + offset_x + randf_range(-20, 20),
			player.global_position.y + spawn_height_offset
		)
		crow.set_meta("target_pos", player.global_position)
		crow.set_meta("dive_active", true)
		add_child(crow)
		_active_crows.append(crow)


func _create_crow() -> Node2D:
	var crow := Area2D.new()
	crow.name = "Crow"
	crow.collision_layer = 0
	crow.collision_mask = 1  # Player layer
	crow.monitoring = true

	# Add collision shape
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(16, 12)
	shape.shape = rect
	crow.add_child(shape)

	# Add a simple sprite placeholder
	var sprite := Sprite2D.new()
	sprite.modulate = Color(0.1, 0.1, 0.15, 1.0)
	crow.add_child(sprite)

	# Connect body entered for damage
	crow.body_entered.connect(_on_crow_hit_body.bind(crow))

	return crow


func _update_crows(delta: float) -> void:
	var to_remove: Array[Node2D] = []

	for crow in _active_crows:
		if not is_instance_valid(crow):
			to_remove.append(crow)
			continue

		if not crow.get_meta("dive_active", false):
			to_remove.append(crow)
			continue

		# Move crow toward target
		var target: Vector2 = crow.get_meta("target_pos", Vector2.ZERO)
		var direction := (target - crow.global_position).normalized()
		crow.global_position += direction * dive_speed * delta

		# If crow passed the target, remove it
		if crow.global_position.y >= target.y + 50:
			crow.set_meta("dive_active", false)
			crow.queue_free()
			to_remove.append(crow)

	for crow in to_remove:
		_active_crows.erase(crow)

	if _active_crows.is_empty():
		wave_ended.emit()


func _on_crow_hit_body(body: Node2D, crow: Area2D) -> void:
	if not body is PlayerSideScroller:
		return
	# Deal damage to the player
	if body.has_method("take_damage"):
		body.take_damage(crow_damage)
	# Remove the crow after hitting
	crow.set_meta("dive_active", false)
	crow.queue_free()
	_active_crows.erase(crow)


func _get_player() -> Node2D:
	var tree := get_tree()
	if tree:
		var players := tree.get_nodes_in_group("player")
		if players.size() > 0:
			return players[0]
	return null
