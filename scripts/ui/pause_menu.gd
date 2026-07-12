extends CanvasLayer
## Pause menu overlay. Autoloaded as PauseMenu.
## Shows a dark overlay with Resume / Save / Quit buttons when ESC is pressed.

var is_open := false

# UI nodes
var _overlay: ColorRect
var _panel: PanelContainer
var _title: Label
var _resume_btn: Button
var _save_btn: Button
var _quit_btn: Button
var _saved_label: Label
var _saved_timer: Timer


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide_menu()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if is_open:
			_resume()
		else:
			_open()
		get_viewport().set_input_as_handled()


func _open() -> void:
	if is_open:
		return
	is_open = true
	_overlay.visible = true
	_panel.visible = true
	GameManager.pause_game()
	_resume_btn.grab_focus()


func _resume() -> void:
	if not is_open:
		return
	is_open = false
	_overlay.visible = false
	_panel.visible = false
	GameManager.resume_game()


func hide_menu() -> void:
	is_open = false
	_overlay.visible = false
	_panel.visible = false


func _build_ui() -> void:
	# Full-screen dark overlay
	_overlay = ColorRect.new()
	_overlay.name = "Overlay"
	_overlay.color = Color(0.0, 0.0, 0.0, 0.65)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	# Centered panel
	var center := CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(center)

	_panel = PanelContainer.new()
	_panel.name = "Panel"
	_panel.custom_minimum_size = Vector2(140, 100)

	# Style the panel with a dark border
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.12)
	style.border_color = Color(0.5, 0.4, 0.15)
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	style.content_margin_left = 12.0
	style.content_margin_right = 12.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	_panel.add_theme_stylebox_override("panel", style)
	center.add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.name = "VBox"
	vbox.add_theme_constant_override("separation", 6)
	_panel.add_child(vbox)

	# Title
	_title = Label.new()
	_title.text = "PAUSED"
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_color_override("font_color", Color("#C8A832"))
	_title.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_title)

	# Spacer
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(spacer)

	# Buttons
	_resume_btn = _make_button("Resume")
	_resume_btn.pressed.connect(_resume)
	vbox.add_child(_resume_btn)

	var collectibles_btn := _make_button("Collectibles")
	collectibles_btn.pressed.connect(_on_collectibles_pressed)
	vbox.add_child(collectibles_btn)

	_save_btn = _make_button("Save")
	_save_btn.pressed.connect(_on_save_pressed)
	vbox.add_child(_save_btn)

	_quit_btn = _make_button("Quit to Menu")
	_quit_btn.pressed.connect(_on_quit_pressed)
	vbox.add_child(_quit_btn)

	# "Saved!" feedback label (hidden by default)
	_saved_label = Label.new()
	_saved_label.text = "Saved!"
	_saved_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_saved_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
	_saved_label.add_theme_font_size_override("font_size", 8)
	_saved_label.visible = false
	vbox.add_child(_saved_label)

	# Timer to hide saved label
	_saved_timer = Timer.new()
	_saved_timer.one_shot = true
	_saved_timer.wait_time = 1.2
	_saved_timer.timeout.connect(func(): _saved_label.visible = false)
	add_child(_saved_timer)


func _make_button(text: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", 8)

	# Dark 8-bit style
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.12, 0.12, 0.18)
	normal.border_color = Color(0.4, 0.35, 0.15)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(0)
	btn.add_theme_stylebox_override("normal", normal)

	var hover := StyleBoxFlat.new()
	hover.bg_color = Color(0.2, 0.18, 0.1)
	hover.border_color = Color(0.78, 0.66, 0.2)
	hover.set_border_width_all(1)
	hover.set_corner_radius_all(0)
	btn.add_theme_stylebox_override("hover", hover)

	var pressed := StyleBoxFlat.new()
	pressed.bg_color = Color(0.25, 0.22, 0.08)
	pressed.border_color = Color(0.78, 0.66, 0.2)
	pressed.set_border_width_all(1)
	pressed.set_corner_radius_all(0)
	btn.add_theme_stylebox_override("pressed", pressed)

	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(0.18, 0.16, 0.08)
	focus.border_color = Color(0.78, 0.66, 0.2)
	focus.set_border_width_all(1)
	focus.set_corner_radius_all(0)
	btn.add_theme_stylebox_override("focus", focus)

	return btn


func _on_save_pressed() -> void:
	SaveManager.save_game()
	_saved_label.visible = true
	_saved_timer.start()


func _on_collectibles_pressed() -> void:
	var tracker = get_node_or_null("/root/CollectibleTrackerUI")
	if tracker:
		tracker.open()


func _on_quit_pressed() -> void:
	SaveManager.save_game()
	is_open = false
	_overlay.visible = false
	_panel.visible = false
	GameManager.resume_game()
	GameManager.change_scene(GameConfig.SCENE_MAIN_MENU)
