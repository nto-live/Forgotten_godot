# scripts/ui/warp_ui.gd
# WarpUI — displays a list of discovered warp locations, highlights the
# current location, and lets the player select a destination to warp to.
extends CanvasLayer

## Emitted when the UI is closed without warping.
signal closed()

## The currently selected warp index in the list.
var _selected_index: int = 0

## Cached list of available warp IDs when the UI was opened.
var _warp_list: Array = []

## The player's current location_id (for highlighting).
var _current_location: String = ""

## UI nodes (created dynamically).
var _panel: PanelContainer = null
var _title_label: Label = null
var _item_container: VBoxContainer = null
var _confirm_label: Label = null
var _is_open: bool = false


func _ready() -> void:
	layer = 90
	_build_ui()
	_panel.visible = false


## Opens the warp UI, populating it with discovered locations.
func open(current_location_id: String = "") -> void:
	_current_location = current_location_id

	var warp_system = get_node_or_null("/root/WarpSystem")
	if not warp_system:
		push_warning("WarpUI: WarpSystem not found.")
		return

	_warp_list = warp_system.get_available_warps()
	if _warp_list.is_empty():
		push_warning("WarpUI: No warp locations discovered yet.")
		return

	_selected_index = 0
	_populate_list()
	_panel.visible = true
	_is_open = true
	get_tree().paused = true


## Closes the warp UI without warping.
func close() -> void:
	_panel.visible = false
	_is_open = false
	get_tree().paused = false
	closed.emit()


func _input(event: InputEvent) -> void:
	if not _is_open:
		return

	if event.is_action_pressed("move_up"):
		_selected_index = max(0, _selected_index - 1)
		_update_selection()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("move_down"):
		_selected_index = min(_warp_list.size() - 1, _selected_index + 1)
		_update_selection()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("interact") or event.is_action_pressed("jump"):
		_confirm_warp()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("pause") or event.is_action_pressed("flee"):
		close()
		get_viewport().set_input_as_handled()


## Confirms the warp to the selected destination.
func _confirm_warp() -> void:
	if _warp_list.is_empty():
		return

	var destination_id: String = _warp_list[_selected_index]
	if destination_id == _current_location:
		# Already here, just close.
		close()
		return

	close()

	var warp_system = get_node_or_null("/root/WarpSystem")
	if warp_system:
		warp_system.warp_to(destination_id)


## Populates the list with warp location entries.
func _populate_list() -> void:
	# Clear existing items.
	for child in _item_container.get_children():
		child.queue_free()

	var warp_system = get_node_or_null("/root/WarpSystem")

	for i in range(_warp_list.size()):
		var warp_id: String = _warp_list[i]
		var data: Dictionary = {}
		if warp_system:
			data = warp_system.get_warp_data(warp_id)

		var label := Label.new()
		var name_text: String = data.get("display_name", warp_id)
		if warp_id == _current_location:
			name_text += " (here)"
		label.text = name_text
		label.add_theme_font_size_override("font_size", 10)
		_item_container.add_child(label)

	_update_selection()


## Updates the visual selection highlight.
func _update_selection() -> void:
	var children := _item_container.get_children()
	for i in range(children.size()):
		var label: Label = children[i] as Label
		if label == null:
			continue
		if i == _selected_index:
			label.modulate = Color(1.0, 1.0, 0.5, 1.0)
		else:
			label.modulate = Color(1.0, 1.0, 1.0, 1.0)


## Builds the UI structure programmatically.
func _build_ui() -> void:
	_panel = PanelContainer.new()
	_panel.anchors_preset = Control.PRESET_CENTER
	_panel.custom_minimum_size = Vector2(200, 150)
	_panel.position = Vector2(60, 45)

	var vbox := VBoxContainer.new()
	_panel.add_child(vbox)

	_title_label = Label.new()
	_title_label.text = "WARP"
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_title_label)

	var separator := HSeparator.new()
	vbox.add_child(separator)

	_item_container = VBoxContainer.new()
	vbox.add_child(_item_container)

	_confirm_label = Label.new()
	_confirm_label.text = "[Jump/Interact] Select  [Esc] Cancel"
	_confirm_label.add_theme_font_size_override("font_size", 8)
	_confirm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_confirm_label)

	add_child(_panel)
