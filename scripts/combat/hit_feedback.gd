extends Node
## Autoload singleton for hit feedback effects: screen shake, particles, hitstop.
## Provides satisfying combat feel through visual/audio feedback.

const SHAKE_DECAY := 8.0
const HITSTOP_THRESHOLD := 0.6  # Intensity above this triggers freeze frame

var _shake_intensity := 0.0
var _shake_timer := 0.0
var _hitstop_timer := 0.0
var _camera: Camera2D = null


func _process(delta: float) -> void:
	# Handle screen shake
	if _shake_timer > 0.0:
		_shake_timer -= delta
		_shake_intensity *= (1.0 - SHAKE_DECAY * delta)
		if _camera:
			_camera.offset = Vector2(
				randf_range(-_shake_intensity, _shake_intensity),
				randf_range(-_shake_intensity, _shake_intensity)
			)
		if _shake_timer <= 0.0:
			_shake_intensity = 0.0
			if _camera:
				_camera.offset = Vector2.ZERO

	# Handle hitstop (freeze frame)
	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta
		if _hitstop_timer <= 0.0:
			Engine.time_scale = 1.0


static func apply_hit_feedback(hit_position: Vector2, intensity: float) -> void:
	## Static entry point for applying hit feedback at a world position.
	## intensity: 0.0 to 1.0 (light hit to heavy hit)
	var instance = Engine.get_main_loop().root.get_node_or_null("HitFeedback")
	if instance:
		instance.do_hit_feedback(hit_position, intensity)


func do_hit_feedback(hit_position: Vector2, intensity: float) -> void:
	intensity = clampf(intensity, 0.0, 1.0)
	_apply_screen_shake(intensity)
	_spawn_hit_particles(hit_position, intensity)
	_play_hit_sound(intensity)
	if intensity >= HITSTOP_THRESHOLD:
		_apply_hitstop(intensity)


func _apply_screen_shake(intensity: float) -> void:
	## Shake the camera proportional to hit intensity.
	_find_camera()
	_shake_intensity = intensity * 4.0
	_shake_timer = 0.15 + intensity * 0.1


func _spawn_hit_particles(hit_position: Vector2, intensity: float) -> void:
	## Spawn a burst of particles at the hit location.
	var particle_count := int(3 + intensity * 5)
	var scene_root := get_tree().current_scene
	if not scene_root:
		return

	for i in range(particle_count):
		var particle := Sprite2D.new()
		var size := int(2 + intensity * 3)
		var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
		var color := Color(1.0, 0.9, 0.5, 1.0).lerp(Color(1.0, 0.3, 0.1, 1.0), randf())
		img.fill(color)
		particle.texture = ImageTexture.create_from_image(img)
		particle.global_position = hit_position
		particle.z_index = 15
		scene_root.add_child(particle)

		# Animate outward burst
		var angle := randf() * TAU
		var dist := 8.0 + randf() * 16.0 * intensity
		var target_pos := hit_position + Vector2(cos(angle), sin(angle)) * dist
		var tween := scene_root.create_tween()
		tween.set_parallel(true)
		tween.tween_property(particle, "global_position", target_pos, 0.2 + randf() * 0.1)
		tween.tween_property(particle, "modulate:a", 0.0, 0.25)
		tween.chain().tween_callback(particle.queue_free)


func _play_hit_sound(intensity: float) -> void:
	## Play a hit sound effect scaled by intensity.
	if intensity > 0.5:
		AudioManager.play_sfx("hit")
	else:
		AudioManager.play_sfx("hit")


func _apply_hitstop(intensity: float) -> void:
	## Brief freeze frame for heavy hits.
	var duration := 0.03 + intensity * 0.04
	Engine.time_scale = 0.05
	_hitstop_timer = duration


func _find_camera() -> void:
	if _camera:
		return
	var cameras := get_tree().get_nodes_in_group("camera")
	if cameras.size() > 0:
		_camera = cameras[0] as Camera2D
	else:
		# Try to find any Camera2D in the scene
		var viewport := get_viewport()
		if viewport:
			_camera = viewport.get_camera_2d()
