extends CanvasLayer
## Inventory screen — displays player stats, items, and equipped weapon.
## Toggle with I key. Pauses the game while open.
## 8-bit styled full-screen overlay matching the game's NES aesthetic.

const BG_COLOR := Color(0.05, 0.05, 0.1, 0.95)
const BORDER_COLOR := Color(0.3, 0.3, 0.4)
const TITLE_COLOR := Color("#C8A832")  # Gold
const STAT_LABEL_COLOR := Color(0.7, 0.7, 0.8)
const STAT_VALUE_COLOR := Color.WHITE
const ITEM_COLOR := Color(0.9, 0.85, 0.6)
const ITEM_EMPTY_COLOR := Color(0.4, 0.4, 0.5)
const SEPARATOR_COLOR := Color(0.25, 0.25, 0.35)

const VIEWPORT_WIDTH := 320
const VIEWPORT_HEIGHT := 240
const TAB_NAMES := ["ITEMS", "ABILITIES"]

var _active := false
var _panel: Panel
var _title_label: Label
var _stats_container: VBoxContainer
var _items_container: VBoxContainer
var _close_hint: Label
var _current_tab := 0


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if _active:
			close_inventory()
		else:
			open_inventory()
		get_viewport().set_input_as_handled()
	
	# Tab switching while inventory is open
	if _active:
		if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
			_current_tab = 1 - _current_tab
			_refresh_display()
			get_viewport().set_input_as_handled()
			return
	
	# Block all other input while inventory is open
	if _active and event is InputEventKey and event.pressed:
		if not event.is_action("inventory"):
			get_viewport().set_input_as_handled()


func open_inventory() -> void:
	_active = true
	_panel.visible = true
	_refresh_display()
	get_tree().paused = true


func close_inventory() -> void:
	_active = false
	_panel.visible = false
	get_tree().paused = false


func _refresh_display() -> void:
	var stats = GameManager.player_stats
	if not stats:
		return
	
	# Update title to show current tab with navigation arrows
	_title_label.text = "◀ %s ▶" % TAB_NAMES[_current_tab]
	
	# Clear previous content
	for child in _stats_container.get_children():
		child.queue_free()
	for child in _items_container.get_children():
		child.queue_free()
	
	if _current_tab == 0:
		# --- Stats Section ---
		_add_stat_row("LEVEL", str(stats.level))
		_add_stat_row("LIFE", "%d / %d" % [stats.life, stats.max_life])
		_add_stat_row("AMMO", "%d / %d" % [stats.ammo, stats.max_ammo])
		_add_stat_row("XP", "%d / %d" % [stats.xp, stats.xp_to_next_level])
		_add_stat_row("CASH", "$%d" % stats.cash)
		
		# Separator
		_add_separator(_stats_container)
		
		# Equipped weapon
		var weapon := "Brass Knuckles"
		if stats.has_item("MachineGun"):
			weapon = "Machine Gun"
		elif stats.has_item("RocketLauncher"):
			weapon = "Rocket Launcher"
		elif stats.has_item("Cane"):
			weapon = "Cane"
		elif stats.has_item("Blackjack"):
			weapon = "Blackjack"
		_add_stat_row("WEAPON", weapon)
		
		# --- Items Section ---
		var items_title := Label.new()
		items_title.text = "-- ITEMS --"
		items_title.add_theme_color_override("font_color", TITLE_COLOR)
		items_title.add_theme_font_size_override("font_size", 8)
		items_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_items_container.add_child(items_title)
		
		if stats.inventory.is_empty():
			var empty_label := Label.new()
			empty_label.text = "  (empty)"
			empty_label.add_theme_color_override("font_color", ITEM_EMPTY_COLOR)
			empty_label.add_theme_font_size_override("font_size", 8)
			_items_container.add_child(empty_label)
		else:
			for item_name in stats.inventory:
				var item_label := Label.new()
				item_label.text = "  %s" % _format_item_name(item_name)
				item_label.add_theme_color_override("font_color", ITEM_COLOR)
				item_label.add_theme_font_size_override("font_size", 8)
				_items_container.add_child(item_label)
	elif _current_tab == 1:
		_refresh_abilities_tab()


func _refresh_abilities_tab() -> void:
	var stats = GameManager.player_stats
	if not stats:
		return

	# Title in items container (right column) — same pattern as items tab
	var abilities_title := Label.new()
	abilities_title.text = "-- ABILITIES --"
	abilities_title.add_theme_color_override("font_color", TITLE_COLOR)
	abilities_title.add_theme_font_size_override("font_size", 8)
	abilities_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_items_container.add_child(abilities_title)

	# Check for acquired abilities
	var has_any_ability := false

	if stats.has_item("DoubleJump"):
		has_any_ability = true
		var ability_label := Label.new()
		ability_label.text = "  Double Jump"
		ability_label.add_theme_color_override("font_color", ITEM_COLOR)
		ability_label.add_theme_font_size_override("font_size", 8)
		_items_container.add_child(ability_label)

		var desc_label := Label.new()
		desc_label.text = "    Jump again while airborne"
		desc_label.add_theme_color_override("font_color", STAT_LABEL_COLOR)
		desc_label.add_theme_font_size_override("font_size", 8)
		_items_container.add_child(desc_label)

	if not has_any_ability:
		var empty_label := Label.new()
		empty_label.text = "  (none acquired)"
		empty_label.add_theme_color_override("font_color", ITEM_EMPTY_COLOR)
		empty_label.add_theme_font_size_override("font_size", 8)
		_items_container.add_child(empty_label)


func _add_stat_row(label_text: String, value_text: String) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var label := Label.new()
	label.text = label_text + ":"
	label.add_theme_color_override("font_color", STAT_LABEL_COLOR)
	label.add_theme_font_size_override("font_size", 8)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	
	var value := Label.new()
	value.text = value_text
	value.add_theme_color_override("font_color", STAT_VALUE_COLOR)
	value.add_theme_font_size_override("font_size", 8)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	
	_stats_container.add_child(row)


func _add_separator(container: VBoxContainer) -> void:
	var sep := ColorRect.new()
	sep.color = SEPARATOR_COLOR
	sep.custom_minimum_size = Vector2(0, 1)
	container.add_child(sep)


func _format_item_name(item_id: String) -> String:
	# Convert PascalCase/camelCase item IDs to readable names
	var result := ""
	for i in item_id.length():
		var c := item_id[i]
		if c == c.to_upper() and i > 0 and item_id[i - 1] != " ":
			result += " "
		result += c
	return result


func _build_ui() -> void:
	_panel = Panel.new()
	_panel.name = "InventoryPanel"
	_panel.position = Vector2(20, 16)
	_panel.size = Vector2(VIEWPORT_WIDTH - 40, VIEWPORT_HEIGHT - 32)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.border_color = BORDER_COLOR
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	_panel.add_theme_stylebox_override("panel", style)
	
	# Title
	_title_label = Label.new()
	_title_label.text = "INVENTORY"
	_title_label.position = Vector2(8, 6)
	_title_label.size = Vector2(VIEWPORT_WIDTH - 56, 14)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", TITLE_COLOR)
	_title_label.add_theme_font_size_override("font_size", 10)
	_panel.add_child(_title_label)
	
	# Stats section (left column)
	_stats_container = VBoxContainer.new()
	_stats_container.position = Vector2(8, 24)
	_stats_container.size = Vector2(120, 160)
	_stats_container.add_theme_constant_override("separation", 2)
	_panel.add_child(_stats_container)
	
	# Items section (right column)
	_items_container = VBoxContainer.new()
	_items_container.position = Vector2(140, 24)
	_items_container.size = Vector2(120, 160)
	_items_container.add_theme_constant_override("separation", 1)
	_panel.add_child(_items_container)
	
	# Close hint at bottom
	_close_hint = Label.new()
	_close_hint.text = "[I] Close"
	_close_hint.position = Vector2(8, VIEWPORT_HEIGHT - 48)
	_close_hint.size = Vector2(VIEWPORT_WIDTH - 56, 12)
	_close_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_close_hint.add_theme_color_override("font_color", STAT_LABEL_COLOR)
	_close_hint.add_theme_font_size_override("font_size", 8)
	_panel.add_child(_close_hint)
	
	add_child(_panel)
