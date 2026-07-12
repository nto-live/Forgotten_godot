extends CanvasLayer
## Full-screen achievement menu showing all achievements by category.
## Accessible from pause menu. Shows locked/unlocked state, progress bars,
## and total completion percentage.

const CATEGORIES := ["story", "exploration", "relationship", "cat_rescue"]
const CATEGORY_LABELS := {
	"story": "Story",
	"exploration": "Exploration",
	"relationship": "Relationships",
	"cat_rescue": "Cat Rescue",
}

var _container: Control
var _bg: ColorRect
var _title_label: Label
var _completion_label: Label
var _tab_container: HBoxContainer
var _scroll_container: ScrollContainer
var _list_container: VBoxContainer
var _close_button: Button
var _tab_buttons: Dictionary = {}  # category -> Button

var _current_category: String = "story"
var _is_open := false


func _ready() -> void:
	layer = 80
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_container.visible = false


func _input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Opens the achievement menu.
func open() -> void:
	_is_open = true
	_container.visible = true
	_refresh_tab(_current_category)
	_update_completion()
	get_tree().paused = true


## Closes the achievement menu.
func close() -> void:
	_is_open = false
	_container.visible = false
	get_tree().paused = false


func _refresh_tab(category: String) -> void:
	_current_category = category

	# Update tab button visuals
	for cat in _tab_buttons.keys():
		var btn: Button = _tab_buttons[cat]
		btn.modulate = Color(1.0, 0.9, 0.3) if cat == category else Color(0.7, 0.7, 0.7)

	# Clear list
	for child in _list_container.get_children():
		child.queue_free()

	# Populate with achievements in this category
	var achievements := AchievementManager.get_all_by_category(category)
	achievements.sort_custom(func(a, b): return a.id < b.id)

	for def in achievements:
		var entry := _create_entry(def)
		_list_container.add_child(entry)


func _create_entry(def: AchievementDefinition) -> Control:
	var is_locked: bool = not AchievementManager.is_unlocked(def.id)
	var hbox := HBoxContainer.new()
	hbox.custom_minimum_size = Vector2(0, 36)
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Icon
	var icon_rect := TextureRect.new()
	icon_rect.custom_minimum_size = Vector2(28, 28)
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if def.icon and not is_locked:
		icon_rect.texture = def.icon
	icon_rect.modulate = Color(1, 1, 1) if not is_locked else Color(0.3, 0.3, 0.3)
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(icon_rect)

	# Info VBox
	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(vbox)

	# Title
	var title_lbl := Label.new()
	if is_locked and def.is_hidden:
		title_lbl.text = "???"
	else:
		title_lbl.text = def.title
	title_lbl.add_theme_font_size_override("font_size", 7)
	title_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3) if not is_locked else Color(0.6, 0.6, 0.6))
	title_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(title_lbl)

	# Description / hint
	var desc_lbl := Label.new()
	if is_locked and def.is_hidden:
		desc_lbl.text = "Hidden achievement"
	else:
		desc_lbl.text = def.description
	desc_lbl.add_theme_font_size_override("font_size", 6)
	desc_lbl.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vbox.add_child(desc_lbl)

	# Progress bar for multi-step achievements
	if is_locked and def.condition_type in ["count", "threshold"]:
		var current := AchievementManager.get_progress(def.id)
		if def.condition_type == "threshold" and def.condition_target == "cats_rescued":
			var park_mgr = get_node_or_null("/root/ParkRestorationManager")
			if park_mgr:
				current = park_mgr.rescued_cats.size()
		var progress_bar := ProgressBar.new()
		progress_bar.custom_minimum_size = Vector2(0, 10)
		progress_bar.min_value = 0
		progress_bar.max_value = def.condition_value
		progress_bar.value = current
		progress_bar.show_percentage = false
		progress_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(progress_bar)

		var progress_lbl := Label.new()
		progress_lbl.text = "%d / %d" % [current, def.condition_value]
		progress_lbl.add_theme_font_size_override("font_size", 6)
		progress_lbl.add_theme_color_override("font_color", Color(0.6, 0.8, 0.6))
		progress_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(progress_lbl)

	# Completion indicator
	if not is_locked:
		var check_lbl := Label.new()
		check_lbl.text = "✓"
		check_lbl.add_theme_font_size_override("font_size", 12)
		check_lbl.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))
		check_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hbox.add_child(check_lbl)

		# Show unlock timestamp below title
		var timestamp_str := AchievementManager.get_unlock_timestamp(def.id)
		var display_date := AchievementManager.format_timestamp_display(timestamp_str)
		var date_lbl := Label.new()
		date_lbl.text = "Unlocked: %s" % display_date
		date_lbl.add_theme_font_size_override("font_size", 5)
		date_lbl.add_theme_color_override("font_color", Color(0.5, 0.6, 0.7))
		date_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		vbox.add_child(date_lbl)

	# Separator
	var sep := HSeparator.new()
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var wrapper := VBoxContainer.new()
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.add_child(hbox)
	wrapper.add_child(sep)
	return wrapper


func _update_completion() -> void:
	var total := AchievementManager.definitions.size()
	var completed := 0
	for id in AchievementManager.definitions.keys():
		if AchievementManager.is_unlocked(id):
			completed += 1
	var pct := 0
	if total > 0:
		pct = int((float(completed) / float(total)) * 100.0)
	_completion_label.text = "Completion: %d/%d (%d%%)" % [completed, total, pct]


func _on_tab_pressed(category: String) -> void:
	_refresh_tab(category)


func _on_close_pressed() -> void:
	close()


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "AchievementMenuContainer"
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_container)

	# Background
	_bg = ColorRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.color = Color(0.05, 0.05, 0.08, 0.95)
	_container.add_child(_bg)

	# Main VBox layout
	var main_vbox := VBoxContainer.new()
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.set("theme_override_constants/separation", 4)
	_container.add_child(main_vbox)

	# Header
	var header := HBoxContainer.new()
	main_vbox.add_child(header)

	_title_label = Label.new()
	_title_label.text = "Achievements"
	_title_label.add_theme_font_size_override("font_size", 10)
	_title_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)

	_completion_label = Label.new()
	_completion_label.text = "Completion: 0/0 (0%)"
	_completion_label.add_theme_font_size_override("font_size", 7)
	_completion_label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))
	header.add_child(_completion_label)

	_close_button = Button.new()
	_close_button.text = "X"
	_close_button.pressed.connect(_on_close_pressed)
	header.add_child(_close_button)

	# Tabs
	_tab_container = HBoxContainer.new()
	_tab_container.set("theme_override_constants/separation", 2)
	main_vbox.add_child(_tab_container)

	for cat in CATEGORIES:
		var btn := Button.new()
		btn.text = CATEGORY_LABELS[cat]
		btn.add_theme_font_size_override("font_size", 7)
		btn.pressed.connect(_on_tab_pressed.bind(cat))
		_tab_container.add_child(btn)
		_tab_buttons[cat] = btn

	# Scroll area
	_scroll_container = ScrollContainer.new()
	_scroll_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(_scroll_container)

	_list_container = VBoxContainer.new()
	_list_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll_container.add_child(_list_container)
