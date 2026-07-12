extends CanvasLayer
## StoryChoiceUI — presents story choices to the player during NPC dialogue.
## Pauses the game, shows choice buttons, applies affinity shifts and flags.

signal choice_made(choice_index: int)

var _overlay: ColorRect
var _panel: PanelContainer
var _vbox: VBoxContainer
var _buttons: Array[Button] = []
var _choices: Array[Dictionary] = []
var _is_active := false


func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("story_choice_ui")
	_build_ui()
	_hide_all()


## Show choices to the player.
## Each choice is a Dictionary: { "text": String, "affinity_shift": int, "flags": Array[String] }
func show_choices(choices: Array) -> void:
	if _is_active:
		return
	_is_active = true
	_choices = []
	for c in choices:
		_choices.append(c)

	get_tree().paused = true

	# Clear old buttons
	for btn in _buttons:
		btn.queue_free()
	_buttons.clear()

	# Create buttons for each choice
	for i in range(_choices.size()):
		var btn := Button.new()
		btn.text = _choices[i].get("text", "Choice %d" % (i + 1))
		btn.custom_minimum_size = Vector2(200, 24)
		btn.pressed.connect(_on_choice_selected.bind(i))
		_vbox.add_child(btn)
		_buttons.append(btn)

	_overlay.visible = true
	_panel.visible = true

	if _buttons.size() > 0:
		_buttons[0].grab_focus()


func _on_choice_selected(index: int) -> void:
	if not _is_active:
		return
	_is_active = false

	var chosen: Dictionary = _choices[index]

	# Apply affinity shift
	var shift: int = chosen.get("affinity_shift", 0)
	if shift != 0:
		StoryManager.shift_affinity(shift)

	# Set flags
	var flags: Array = chosen.get("flags", [])
	for flag_name in flags:
		StoryManager.set_flag(str(flag_name))

	get_tree().paused = false
	_hide_all()
	choice_made.emit(index)


func _hide_all() -> void:
	_overlay.visible = false
	_panel.visible = false


func _build_ui() -> void:
	# Dark overlay
	_overlay = ColorRect.new()
	_overlay.color = Color(0.0, 0.0, 0.0, 0.6)
	_overlay.size = Vector2(320, 240)
	_overlay.position = Vector2.ZERO
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_overlay)

	# Panel container
	_panel = PanelContainer.new()
	_panel.size = Vector2(220, 120)
	_panel.position = Vector2(50, 60)
	add_child(_panel)

	# VBox for choice buttons
	_vbox = VBoxContainer.new()
	_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_vbox.add_theme_constant_override("separation", 8)
	_panel.add_child(_vbox)
