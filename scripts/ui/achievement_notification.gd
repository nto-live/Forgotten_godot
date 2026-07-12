extends CanvasLayer
## Non-intrusive achievement unlock notification.
## Shows a slide-in popup in the top-right corner with icon, title, and description.
## Queues notifications if multiple unlock at once. Suppresses during cutscenes.

const DISPLAY_DURATION := 4.0
const SLIDE_DURATION := 0.4
const FADE_DURATION := 0.5
const PANEL_WIDTH := 180.0
const PANEL_HEIGHT := 44.0
const PANEL_MARGIN := 4.0

var _container: Control
var _panel: PanelContainer
var _icon_rect: TextureRect
var _title_label: Label
var _desc_label: Label

var _queue: Array = []  # Array of {id, title, description, icon}
var _is_showing := false
var _elapsed := 0.0
var _state: String = "idle"  # "idle", "slide_in", "display", "fade_out"
var _suppressed := false


func _ready() -> void:
	layer = 90
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_container.visible = false

	# Connect to AchievementManager signals
	if AchievementManager.has_signal("achievement_def_unlocked"):
		AchievementManager.achievement_def_unlocked.connect(_on_achievement_def_unlocked)


func _process(delta: float) -> void:
	if _state == "idle":
		_try_show_next()
		return

	_elapsed += delta

	match _state:
		"slide_in":
			var t := clampf(_elapsed / SLIDE_DURATION, 0.0, 1.0)
			var ease_t := 1.0 - pow(1.0 - t, 3.0)  # Ease out cubic
			_panel.position.x = 320.0 - PANEL_MARGIN - (PANEL_WIDTH * ease_t)
			if t >= 1.0:
				_state = "display"
				_elapsed = 0.0

		"display":
			if _elapsed >= DISPLAY_DURATION:
				_state = "fade_out"
				_elapsed = 0.0

		"fade_out":
			var t := clampf(_elapsed / FADE_DURATION, 0.0, 1.0)
			_panel.modulate.a = 1.0 - t
			if t >= 1.0:
				_hide_current()


func _on_achievement_def_unlocked(id: String) -> void:
	if not AchievementManager.definitions.has(id):
		return
	var def = AchievementManager.definitions[id]
	_queue.append({
		"id": id,
		"title": def.title,
		"description": def.description,
		"icon": def.icon,
	})


func _try_show_next() -> void:
	if _queue.is_empty():
		return
	if _suppressed:
		return

	# Check if in cutscene (DialogueUI visible or tree paused for dialogue)
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and "visible" in dialogue_ui and dialogue_ui.visible:
		return

	var entry: Dictionary = _queue.pop_front()
	_show_notification(entry)


func _show_notification(entry: Dictionary) -> void:
	_title_label.text = entry.get("title", "Achievement Unlocked")
	_desc_label.text = entry.get("description", "")
	var icon_tex = entry.get("icon", null)
	if icon_tex:
		_icon_rect.texture = icon_tex
		_icon_rect.visible = true
	else:
		_icon_rect.visible = false

	_panel.modulate.a = 1.0
	_panel.position.x = 320.0  # Start off-screen right
	_panel.position.y = PANEL_MARGIN
	_container.visible = true
	_is_showing = true
	_state = "slide_in"
	_elapsed = 0.0


func _hide_current() -> void:
	_container.visible = false
	_is_showing = false
	_state = "idle"
	_elapsed = 0.0


## Call to suppress notifications (e.g., during cutscenes).
func suppress() -> void:
	_suppressed = true


## Call to resume notifications after cutscene ends.
func resume() -> void:
	_suppressed = false


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "NotificationContainer"
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	_panel.size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	_panel.position = Vector2(320.0, PANEL_MARGIN)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Style the panel
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.15, 0.9)
	style.border_color = Color(0.9, 0.75, 0.2, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(3)
	style.set_content_margin_all(4)
	_panel.add_theme_stylebox_override("panel", style)
	_container.add_child(_panel)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(hbox)

	_icon_rect = TextureRect.new()
	_icon_rect.custom_minimum_size = Vector2(32, 32)
	_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_icon_rect)

	var vbox := VBoxContainer.new()
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(vbox)

	_title_label = Label.new()
	_title_label.text = "Achievement Unlocked"
	_title_label.add_theme_font_size_override("font_size", 8)
	_title_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_title_label)

	_desc_label = Label.new()
	_desc_label.text = ""
	_desc_label.add_theme_font_size_override("font_size", 6)
	_desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.85))
	_desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_desc_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(_desc_label)
