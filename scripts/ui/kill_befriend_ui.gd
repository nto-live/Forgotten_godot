extends CanvasLayer
## Kill/Befriend choice UI shown after the Final Boss is defeated.
## Pauses the game, shows two dramatic options, then triggers the ending flow.

signal choice_made(choice: String)

var _overlay: ColorRect
var _kill_btn: Button
var _befriend_btn: Button
var _title_label: Label
var _is_active := false


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_hide_all()


func show_choice() -> void:
	if _is_active:
		return
	_is_active = true
	get_tree().paused = true

	_overlay.visible = true
	_overlay.modulate.a = 0.0
	_title_label.visible = true
	_title_label.text = "What will you do?"

	# Fade in overlay
	var tween := create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_overlay, "modulate:a", 1.0, 0.5)
	tween.tween_interval(1.5)
	tween.tween_callback(_show_buttons)


func _show_buttons() -> void:
	_kill_btn.visible = true
	_befriend_btn.visible = true
	_kill_btn.grab_focus()


func _on_kill_pressed() -> void:
	if not _is_active:
		return
	_is_active = false

	StoryManager.set_flag("final_boss_killed")
	choice_made.emit("kill")
	_trigger_ending()


func _on_befriend_pressed() -> void:
	if not _is_active:
		return
	_is_active = false

	StoryManager.set_flag("final_boss_befriended")
	choice_made.emit("befriend")
	_trigger_ending()


func _trigger_ending() -> void:
	get_tree().paused = false
	_hide_all()

	# Use EndingPresenter if available as autoload or node.
	var presenter = get_node_or_null("/root/EndingPresenter")
	if presenter and presenter.has_method("trigger_ending"):
		presenter.trigger_ending()
	else:
		# Fallback: calculate ending and load scene directly.
		var result: EndingResult = EndingCalculator.calculate_ending()
		var scene_path := "res://scenes/endings/ending_screen.tscn"
		match result.variant:
			"kill":
				scene_path = "res://scenes/endings/ending_kill.tscn"
			"befriend":
				scene_path = "res://scenes/endings/ending_befriend.tscn"
			_:
				scene_path = "res://scenes/endings/ending_neutral.tscn"
		GameManager.change_scene(scene_path)


func _hide_all() -> void:
	_overlay.visible = false
	_kill_btn.visible = false
	_befriend_btn.visible = false
	_title_label.visible = false


func _build_ui() -> void:
	# Dark overlay
	_overlay = ColorRect.new()
	_overlay.color = Color(0.0, 0.0, 0.0, 0.75)
	_overlay.size = Vector2(320, 240)
	_overlay.position = Vector2.ZERO
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	# Title label
	_title_label = Label.new()
	_title_label.text = "What will you do?"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.size = Vector2(320, 30)
	_title_label.position = Vector2(0, 60)
	_title_label.add_theme_font_size_override("font_size", 14)
	_title_label.add_theme_color_override("font_color", Color.WHITE)
	add_child(_title_label)

	# Kill button
	_kill_btn = Button.new()
	_kill_btn.text = "KILL"
	_kill_btn.custom_minimum_size = Vector2(80, 30)
	_kill_btn.size = Vector2(80, 30)
	_kill_btn.position = Vector2(50, 130)
	_kill_btn.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
	_kill_btn.pressed.connect(_on_kill_pressed)
	add_child(_kill_btn)

	# Befriend button
	_befriend_btn = Button.new()
	_befriend_btn.text = "BEFRIEND"
	_befriend_btn.custom_minimum_size = Vector2(80, 30)
	_befriend_btn.size = Vector2(80, 30)
	_befriend_btn.position = Vector2(190, 130)
	_befriend_btn.add_theme_color_override("font_color", Color(0.3, 0.5, 1.0))
	_befriend_btn.pressed.connect(_on_befriend_pressed)
	add_child(_befriend_btn)
