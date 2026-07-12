class_name BreakableWall
extends StaticBody2D
## Destructible wall that reveals a hidden passage or secret area.
## Takes damage from singing attacks. Shows visual crack feedback.

signal wall_destroyed

@export var hp: int = 10
@export var crack_stages: int = 3  # Number of visual crack levels before breaking
@export var reveal_scene: String = ""  # Optional scene path to reveal on break
@export var linked_secret_id: String = ""  # SecretArea to trigger on destruction

var _current_hp: int
var _crack_level: int = 0
var _destroyed := false

@onready var _sprite: Sprite2D = $Sprite2D if has_node("Sprite2D") else null


func _ready() -> void:
	_current_hp = hp
	add_to_group("breakable_walls")
	collision_layer = 4  # Ground layer
	collision_mask = 0


## Called when a singing attack or melee attack hits this wall.
func take_damage(amount: int) -> void:
	if _destroyed:
		return

	_current_hp -= amount
	_update_crack_visual()

	# Screen shake feedback
	var rumble = get_node_or_null("/root/RumbleManager")
	if rumble and rumble.has_method("rumble"):
		rumble.rumble(0.1, 0.3)

	if _current_hp <= 0:
		_break()


func _update_crack_visual() -> void:
	var hp_ratio := float(_current_hp) / float(hp)
	var new_crack_level := crack_stages - ceili(hp_ratio * float(crack_stages))
	new_crack_level = clampi(new_crack_level, 0, crack_stages - 1)

	if new_crack_level != _crack_level:
		_crack_level = new_crack_level
		# Darken sprite to show damage
		if _sprite:
			var darkness := 1.0 - (float(_crack_level) / float(crack_stages)) * 0.4
			_sprite.modulate = Color(darkness, darkness, darkness)


func _break() -> void:
	_destroyed = true
	wall_destroyed.emit()

	# Spawn break particles
	_spawn_break_particles()

	# Trigger linked secret area
	if not linked_secret_id.is_empty():
		var secrets := get_tree().get_nodes_in_group("secret_areas")
		for secret in secrets:
			if secret is SecretArea and secret.secret_id == linked_secret_id:
				secret.discover()
				break

	# Play break sound
	AudioManager.play_sfx("hit")

	# Remove the wall
	queue_free()


func _spawn_break_particles() -> void:
	var particles := GPUParticles2D.new()
	particles.emitting = true
	particles.one_shot = true
	particles.amount = 8
	particles.lifetime = 0.6
	particles.global_position = global_position

	var material := ParticleProcessMaterial.new()
	material.direction = Vector3(0, -1, 0)
	material.spread = 45.0
	material.initial_velocity_min = 40.0
	material.initial_velocity_max = 80.0
	material.gravity = Vector3(0, 200, 0)
	particles.process_material = material

	# Add to parent so it persists after this node is freed
	get_parent().add_child(particles)

	# Auto-cleanup after particles finish
	get_tree().create_timer(1.0).timeout.connect(particles.queue_free)
