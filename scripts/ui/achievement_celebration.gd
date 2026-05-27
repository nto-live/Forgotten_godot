extends CanvasLayer
## Triumphant rockstar achievement celebration overlay.
## Displays a massive rock stage, animated plumes of fire, and plays synthesized heavy-metal guitar solos.
## Autoloaded as AchievementCelebration.

const CELEBRATION_DURATION := 3.8
const FIRE_SPAWN_INTERVAL := 0.02  # Spawn particles very frequently for thick plumes
const FIRE_MAX_PARTICLES := 120

var _container: Control
var _bg_overlay: ColorRect
var _spotlight_left: Polygon2D
var _spotlight_right: Polygon2D
var _title_label: Label
var _subtitle_label: Label
var _rockstar_header: Label
var _fire_particles: Array[ColorRect] = []

var _is_showing := false
var _elapsed := 0.0
var _fire_timer := 0.0

# Procedural heavy metal synth variables
var _audio_player: AudioStreamPlayer
var _generator: AudioStreamGenerator
var _playback: AudioStreamGeneratorPlayback
var _audio_time := 0.0

func _ready() -> void:
	layer = 95  # Render on top of everything
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	_build_ui()
	_container.visible = false
	
	_setup_audio()


func _setup_audio() -> void:
	_audio_player = AudioStreamPlayer.new()
	_audio_player.bus = "Music"
	add_child(_audio_player)
	
	_generator = AudioStreamGenerator.new()
	_generator.mix_rate = 22050
	_generator.buffer_length = 0.4
	_audio_player.stream = _generator


func _process(delta: float) -> void:
	if not _is_showing:
		return
	
	_elapsed += delta
	
	# Animate spotlight sweep
	var sweep := sin(_elapsed * 3.5) * 45.0
	_spotlight_left.rotation = deg_to_rad(30.0 + sweep)
	_spotlight_right.rotation = deg_to_rad(-30.0 - sweep)
	
	# Animate text vibration (rockstar shake)
	var shake := Vector2(randf_range(-2.0, 2.0), randf_range(-2.0, 2.0))
	_title_label.position = _container.size * 0.5 + Vector2(-_title_label.size.x * 0.5, -15.0) + shake
	
	# Pulsate Rockstar Header
	var scale_factor := 1.0 + sin(_elapsed * 12.0) * 0.08
	_rockstar_header.scale = Vector2(scale_factor, scale_factor)
	
	# Animate fire particles
	_update_fire(delta)
	
	# Synthesize metal audio frames
	_synthesize_audio()
	
	# Handle end of celebration
	if _elapsed >= CELEBRATION_DURATION:
		_hide_celebration()


func _synthesize_audio() -> void:
	if not _audio_player.playing:
		return
	_playback = _audio_player.get_stream_playback()
	if not _playback:
		return
	
	var frames_to_fill := _playback.get_frames_available()
	while frames_to_fill > 0:
		var sample := _generate_metal_sample(_audio_time)
		_playback.push_frame(Vector2(sample, sample))
		_audio_time += 1.0 / 22050.0
		frames_to_fill -= 1


func _generate_metal_sample(t: float) -> float:
	# Epic rock power chord riff progression: E2, G2, A2, A#2, A2, G2, E2, E3
	# 16th note BPM 140 = 0.107 seconds
	var note_duration := 0.107
	var note_index := int(t / note_duration)
	
	var scale: Array[float] = [82.41, 98.00, 110.00, 116.54, 110.00, 98.00, 82.41, 164.81]
	var freq: float = scale[note_index % scale.size()]
	
	# Power chord fifth and octave multipliers
	var freq_fifth: float = freq * 1.5
	var freq_octave: float = freq * 2.0
	
	# Square wave (high harmonics) + sine waves
	var osc1 := 1.0 if sin(t * freq * TAU) > 0.0 else -1.0
	var osc2 := sin(t * freq_fifth * TAU)
	var osc3 := 1.0 if sin(t * freq_octave * TAU) > 0.0 else -1.0
	
	# High gain distortion clipping
	var mix := (osc1 * 0.4 + osc2 * 0.3 + osc3 * 0.3)
	var distorted := clampf(mix * 6.0, -0.85, 0.85)
	
	# Volume pluck decay envelope
	var note_t := fmod(t, note_duration)
	var env := exp(-note_t * 9.5)
	
	# High intensity drum beat (kick + snare combo rhythm)
	var drum_t := fmod(t, 0.214)
	var kick := sin(drum_t * 65.0 * TAU) * exp(-drum_t * 22.0) * 0.3
	
	return (distorted * env + kick) * 0.35


func celebrate(ach_name: String, desc: String) -> void:
	_title_label.text = ach_name.to_upper()
	_subtitle_label.text = desc
	
	_elapsed = 0.0
	_fire_timer = 0.0
	_audio_time = 0.0
	_is_showing = true
	_container.visible = true
	
	# Rumble for epic feeling
	RumbleManager.rumble(0.6, 0.4, 0.6)
	
	# Play generator audio
	_audio_player.play()


func _hide_celebration() -> void:
	_is_showing = false
	_container.visible = false
	_audio_player.stop()
	
	# Clear fire
	for particle in _fire_particles:
		if is_instance_valid(particle):
			particle.queue_free()
	_fire_particles.clear()


func _update_fire(delta: float) -> void:
	_fire_timer += delta
	if _fire_timer >= FIRE_SPAWN_INTERVAL:
		_fire_timer = 0.0
		# Spawn left plume and right plume
		_spawn_fire_particle(Vector2(20.0, 240.0), Vector2(randf_range(15.0, 55.0), randf_range(-180.0, -280.0)))
		_spawn_fire_particle(Vector2(300.0, 240.0), Vector2(randf_range(-15.0, -55.0), randf_range(-180.0, -280.0)))

	# Animate current fire particles
	var index := 0
	while index < _fire_particles.size():
		var p := _fire_particles[index]
		if not is_instance_valid(p):
			_fire_particles.remove_at(index)
			continue
		
		# Apply velocity
		var vel: Vector2 = p.get_meta("velocity")
		p.position += vel * delta
		
		# Sway
		var sway_freq: float = p.get_meta("sway_freq")
		var sway_amp: float = p.get_meta("sway_amp")
		p.position.x += sin(_elapsed * sway_freq) * sway_amp * delta
		
		# Shrink and shift color
		var life: float = p.get_meta("life") + delta
		p.set_meta("life", life)
		var max_life: float = p.get_meta("max_life")
		
		var t := clampf(life / max_life, 0.0, 1.0)
		p.scale = Vector2.ONE * (1.0 - t * 0.8)
		
		# Blend from white-hot yellow to blazing orange, deep red, and dark gray smoke
		if t < 0.2:
			p.color = Color(1.0, 1.0, 0.3).lerp(Color(1.0, 0.6, 0.0), t / 0.2)
		elif t < 0.6:
			p.color = Color(1.0, 0.6, 0.0).lerp(Color(0.9, 0.1, 0.0), (t - 0.2) / 0.4)
		else:
			p.color = Color(0.9, 0.1, 0.0).lerp(Color(0.2, 0.2, 0.2, 0.0), (t - 0.6) / 0.4)
		
		if t >= 1.0:
			p.queue_free()
			_fire_particles.remove_at(index)
		else:
			index += 1


func _spawn_fire_particle(pos: Vector2, vel: Vector2) -> void:
	if _fire_particles.size() >= FIRE_MAX_PARTICLES:
		return
	
	var p := ColorRect.new()
	p.size = Vector2(randf_range(8.0, 14.0), randf_range(8.0, 14.0))
	p.pivot_offset = p.size * 0.5
	p.position = pos - p.pivot_offset
	p.color = Color(1.0, 1.0, 0.7)  # White-hot core
	
	p.set_meta("velocity", vel)
	p.set_meta("life", 0.0)
	p.set_meta("max_life", randf_range(0.6, 1.1))
	p.set_meta("sway_freq", randf_range(5.0, 12.0))
	p.set_meta("sway_amp", randf_range(20.0, 60.0))
	
	_container.add_child(p)
	_fire_particles.append(p)


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "CelebrationContainer"
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	
	# Semi-transparent backing
	_bg_overlay = ColorRect.new()
	_bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg_overlay.color = Color(0.04, 0.04, 0.08, 0.7)
	_bg_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.add_child(_bg_overlay)
	
	# Spotlight left
	_spotlight_left = Polygon2D.new()
	_spotlight_left.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(-40, 240), Vector2(40, 240)
	])
	_spotlight_left.color = Color(1.0, 0.8, 0.2, 0.25)
	_spotlight_left.position = Vector2(40.0, 0.0)
	_container.add_child(_spotlight_left)
	
	# Spotlight right
	_spotlight_right = Polygon2D.new()
	_spotlight_right.polygon = PackedVector2Array([
		Vector2(0, 0), Vector2(-40, 240), Vector2(40, 240)
	])
	_spotlight_right.color = Color(0.2, 0.8, 1.0, 0.25)
	_spotlight_right.position = Vector2(280.0, 0.0)
	_container.add_child(_spotlight_right)
	
	# Rockstar Header text
	_rockstar_header = Label.new()
	_rockstar_header.text = "⚡ ROCKSTAR ACHIEVEMENT UNLOCKED! ⚡"
	_rockstar_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rockstar_header.add_theme_font_size_override("font_size", 11)
	_rockstar_header.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	_rockstar_header.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_rockstar_header.add_theme_constant_override("shadow_offset_x", 1)
	_rockstar_header.add_theme_constant_override("shadow_offset_y", 1)
	_rockstar_header.pivot_offset = Vector2(160, 5)
	_rockstar_header.position = Vector2(0, 60.0)
	_rockstar_header.size = Vector2(320, 20)
	_container.add_child(_rockstar_header)
	
	# Main Achievement Title Label
	_title_label = Label.new()
	_title_label.text = "🎸 NEON HELLFIRE DESTROYER 🎸"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 11)
	_title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_title_label.add_theme_color_override("font_shadow_color", Color(0.9, 0.0, 0.1, 0.8)) # Red outline shadow
	_title_label.add_theme_constant_override("shadow_offset_x", 2)
	_title_label.add_theme_constant_override("shadow_offset_y", 2)
	_title_label.size = Vector2(320, 30)
	_title_label.position = Vector2(0, 105.0)
	_container.add_child(_title_label)
	
	# Subtitle description label
	_subtitle_label = Label.new()
	_subtitle_label.text = "Milestone achieved!"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.add_theme_font_size_override("font_size", 7)
	_subtitle_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9))
	_subtitle_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_subtitle_label.add_theme_constant_override("shadow_offset_x", 1)
	_subtitle_label.add_theme_constant_override("shadow_offset_y", 1)
	_subtitle_label.position = Vector2(0, 160.0)
	_subtitle_label.size = Vector2(320, 20)
	_container.add_child(_subtitle_label)
