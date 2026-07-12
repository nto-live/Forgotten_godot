extends CanvasLayer
## Collectible tracker panel showing found vs total collectibles.
## Accessible from the pause menu via a "Collectibles" button.

var _container: Control
var _bg: ColorRect
var _title_label: Label
var _summary_label: Label
var _list_container: VBoxContainer
var _close_button: Button
var _is_open := false


func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_container.visible = false
	InventoryManager.inventory_changed.connect(_on_inventory_changed)


func _input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()


## Opens the collectible tracker panel.
func open() -> void:
	_is_open = true
	_container.visible = true
	_refresh_display()


## Closes the collectible tracker panel.
func close() -> void:
	_is_open = false
	_container.visible = false


func _on_inventory_changed(_item_id: String, _added: bool) -> void:
	if _is_open:
		_refresh_display()


func _refresh_display() -> void:
	# Get found collectibles from inventory
	var found_items: Array = InventoryManager.get_items_by_type("collectibles")
	var found_count: int = found_items.size()

	# Get total collectibles from item database
	var all_collectibles: Array = ItemDatabase.get_items_by_type("collectible")
	var total_count: int = all_collectibles.size()

	# Calculate percentage
	var pct: int = 0
	if total_count > 0:
		pct = int((float(found_count) / float(total_count)) * 100.0)

	_summary_label.text = "Collectibles: %d / %d (%d%%)" % [found_count, total_count, pct]

	# Clear and rebuild list
	for child in _list_container.get_children():
		child.queue_free()

	# Show each collectible with found/not-found status
	for item_data in all_collectibles:
		var lbl := Label.new()
		var is_found := found_items.has(item_data.id)
		if is_found:
			lbl.text = "✓ %s" % item_data.name
			lbl.add_theme_color_override("font_color", Color(0.4, 1.0, 0.4))
		else:
			lbl.text = "○ ???"
			lbl.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		lbl.add_theme_font_size_override("font_size", 7)
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_list_container.add_child(lbl)


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "CollectibleTrackerContainer"
	_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_container)

	# Background
	_bg = ColorRect.new()
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.color = Color(0.05, 0.05, 0.08, 0.95)
	_container.add_child(_bg)

	# Main layout
	var main_vbox := VBoxContainer.new()
	main_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_vbox.set("theme_override_constants/separation", 4)
	_container.add_child(main_vbox)

	# Header
	var header := HBoxContainer.new()
	main_vbox.add_child(header)

	_title_label = Label.new()
	_title_label.text = "Collectibles"
	_title_label.add_theme_font_size_override("font_size", 10)
	_title_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title_label)

	_close_button = Button.new()
	_close_button.text = "X"
	_close_button.pressed.connect(close)
	header.add_child(_close_button)

	# Summary
	_summary_label = Label.new()
	_summary_label.text = "Collectibles: 0 / 0 (0%)"
	_summary_label.add_theme_font_size_override("font_size", 8)
	_summary_label.add_theme_color_override("font_color", Color(0.7, 0.9, 0.7))
	main_vbox.add_child(_summary_label)

	# Scroll area for list
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(scroll)

	_list_container = VBoxContainer.new()
	_list_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list_container)
