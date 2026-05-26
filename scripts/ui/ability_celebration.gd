extends CanvasLayer
## Triumphant celebration overlay shown when the player picks up an ability.
## Displays a centered message with animated wings and confetti particle bursts.
## Autoloaded as AbilityCelebration.

const DISPLAY_DURATION := 2.5
const WING_FLAP_SPEED := 4.0
const CONFETTI_COUNT := 40

var _container: Control
var _title_label: Label
var _subtitle_label: Label
var _left_wing: Label
var _right_wing: Label
var _confetti_particles: Array[ColorRect] = []
var _is_showing := false
var _elapsed := 0.0


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_container.visible = false


func _process(delta: float) -> void:
	if not _is_showing:
		return
	
	_elapsed += delta
	
	# Animate wings flapping
	var flap := sin(_elapsed * WING_FLAP_SPEED * TAU) * 8.0
	_left_wing.rotation = deg_to_rad(-10.0 + flap)
	_right_wing.rotation = deg_to_rad(10.0 - flap)
	
	# Animate confetti falling
	for particle in _confetti_particles:
		if not is_instance_valid(particle):
			continue
		particle.position.y += particle.get_meta("fall_speed") * delta
		particle.position.x += sin(_elapsed * particle.get_meta("sway_freq")) * particle.get_meta("sway_amp") * delta
		particle.rotation += particle.get_meta("spin_speed") * delta
		# Fade out near the end
		if _elapsed > DISPLAY_DURATION - 0.5:
			particle.modulate.a = maxf(0.0, (DISPLAY_DURATION - _elapsed) * 2.0)
	
	# Fade out title near end
	if _elapsed > DISPLAY_DURATION - 0.6:
		var fade := maxf(0.0, (DISPLAY_DURATION - _elapsed) / 0.6)
		_title_label.modulate.a = fade
		_subtitle_label.modulate.a = fade
		_left_wing.modulate.a = fade
		_right_wing.modulate.a = fade
	
	# End celebration
	if _elapsed >= DISPLAY_DURATION:
		_hide_celebration()


## Show the ability celebration. Call this when the player picks up any ability.
## ability_name: Display name shown to the player (e.g. "Double Jump")
## subtitle: Optional flavor text (e.g. "Press Jump again mid-air!")
func celebrate(ability_name: String, subtitle: String = "") -> void:
	if _is_showing:
		_hide_celebration()
	
	_title_label.text = ability_name.to_upper()
	_subtitle_label.text = subtitle if subtitle != "" else "NEW ABILITY UNLOCKED!"
	_subtitle_label.visible = true
	
	_elapsed = 0.0
	_is_showing = true
	_container.visible = true
	
	# Reset wing modulate
	_left_wing.modulate.a = 1.0
	_right_wing.modulate.a = 1.0
	_title_label.modulate.a = 1.0
	_subtitle_label.modulate.a = 1.0
	
	# Spawn confetti
	_spawn_confetti()
	
	# Rumble for celebration
	RumbleManager.rumble(0.4, 0.3, 0.4)
	
	# Play a celebratory sound
	AudioManager.play_sfx("levelup")


func _hide_celebration() -> void:
	_is_showing = false
	_container.visible = false
	# Clean up confetti
	for particle in _confetti_particles:
		if is_instance_valid(particle):
			particle.queue_free()
	_confetti_particles.clear()


func _spawn_confetti() -> void:
	# Clear old confetti
	for particle in _confetti_particles:
		if is_instance_valid(particle):
			particle.queue_free()
	_confetti_particles.clear()
	
	var viewport_size := Vector2(320, 240)  # Game viewport size
	
	for i in CONFETTI_COUNT:
		var particle := ColorRect.new()
		particle.size = Vector2(randf_range(2.0, 5.0), randf_range(2.0, 5.0))
		particle.color = _random_confetti_color()
		particle.position = Vector2(
			randf_range(20.0, viewport_size.x - 20.0),
			randf_range(-40.0, -5.0)
		)
		particle.pivot_offset = particle.size * 0.5
		particle.set_meta("fall_speed", randf_range(40.0, 120.0))
		particle.set_meta("sway_freq", randf_range(1.5, 4.0))
		particle.set_meta("sway_amp", randf_range(15.0, 40.0))
		particle.set_meta("spin_speed", randf_range(-6.0, 6.0))
		_container.add_child(particle)
		_confetti_particles.append(particle)


func _random_confetti_color() -> Color:
	var colors := [
		Color(1.0, 0.84, 0.0),    # Gold
		Color(1.0, 0.2, 0.3),     # Red
		Color(0.2, 0.8, 1.0),     # Cyan
		Color(0.4, 1.0, 0.4),     # Green
		Color(1.0, 0.5, 0.0),     # Orange
		Color(0.8, 0.3, 1.0),     # Purple
		Color(1.0, 1.0, 1.0),     # White
	]
	return colors[randi() % colors.size()]


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "CelebrationContainer"
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)
	
	# Center container for the message
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.add_child(center)
	
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(vbox)
	
	# Wing + Title row
	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hbox.add_theme_constant_override("separation", 4)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(hbox)
	
	# Left wing
	_left_wing = Label.new()
	_left_wing.text = "◄◄═╗"
	_left_wing.add_theme_color_override("font_color", Color(1.0, 0.84, 0.0))
	_left_wing.add_theme_font_size_override("font_size", 14)
	_left_wing.pivot_offset = Vector2(40, 10)
	hbox.add_child(_left_wing)
	
	# Title
	_title_label = Label.new()
	_title_label.text = "ABILITY"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	_title_label.add_theme_font_size_override("font_size", 14)
	
	# Add outline/shadow for readability
	_title_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_title_label.add_theme_constant_override("shadow_offset_x", 1)
	_title_label.add_theme_constant_override("shadow_offset_y", 1)
	hbox.add_child(_title_label)
	
	# Right wing
	_right_wing = Label.new()
	_right_wing.text = "╔═►►"
	_right_wing.add_theme_color_override("font_color", Color(1.0, 0.84, 0.0))
	_right_wing.add_theme_font_size_override("font_size", 14)
	_right_wing.pivot_offset = Vector2(0, 10)
	hbox.add_child(_right_wing)
	
	# Subtitle
	_subtitle_label = Label.new()
	_subtitle_label.text = "NEW ABILITY UNLOCKED!"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_label.add_theme_color_override("font_color", Color(0.9, 0.85, 0.4))
	_subtitle_label.add_theme_font_size_override("font_size", 8)
	_subtitle_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	_subtitle_label.add_theme_constant_override("shadow_offset_x", 1)
	_subtitle_label.add_theme_constant_override("shadow_offset_y", 1)
	vbox.add_child(_subtitle_label)
