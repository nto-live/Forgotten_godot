extends CanvasLayer
## Dialogue UI panel — displays NPC conversations with typewriter effect and choices.
## Add this as a child of the main scene or as an autoloaded scene.

const CHARS_PER_SECOND := 30.0
const PANEL_WIDTH := 320
const PANEL_HEIGHT := 64
const PANEL_Y := 176  # 240 - 64 = bottom of screen
const BORDER_COLOR := Color(0.2, 0.2, 0.25, 1.0)
const BG_COLOR := Color(0.05, 0.05, 0.1, 0.95)
const BORDER_WIDTH := 2
const NAME_COLOR := Color("#C8A832")
const TEXT_COLOR := Color.WHITE
const CHOICE_COLOR := Color.WHITE
const CHOICE_SELECTED_COLOR := Color("#C8A832")
const ARROW_BLINK_SPEED := 2.5

# --- Mode constants ---
enum Mode { MODE_DIALOGUE, MODE_SHOP, MODE_MESSAGE }

# --- Nodes (created in _ready) ---
var _panel: Panel = null
var _name_label: Label = null
var _text_label: Label = null
var _choice_container: VBoxContainer = null
var _advance_indicator: Label = null

# --- Shop nodes (created in _ready) ---
var _shop_panel: Panel = null
var _shop_title_label: Label = null
var _shop_balance_label: Label = null
var _shop_item_container: VBoxContainer = null
var _shop_confirm_label: Label = null

# --- State ---
var _active := false
var _current_mode: Mode = Mode.MODE_DIALOGUE
var _npc_id: String = ""
var _npc_display_name: String = ""
var _current_conversation: Dictionary = {}
var _lines: Array = []
var _current_line_index: int = 0
var _typewriter_progress: float = 0.0
var _typewriter_complete := false
var _full_text: String = ""
var _showing_choices := false
var _choices: Array = []
var _selected_choice: int = 0
var _arrow_timer: float = 0.0
var _arrow_visible := true

# --- Shop state ---
var _shop_npc_id: String = ""
var _shop_items: Array = []
var _shop_currency: String = "cash"
var _shop_selected_index: int = 0
var _shop_confirming := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 100  # Render above everything
	_build_ui()
	_build_shop_ui()
	_hide_panel()
	_hide_shop_panel()
	DialogueManager.register_ui(self)


func _process(delta: float) -> void:
	if not _active:
		return

	# Shop and message modes don't use typewriter
	if _current_mode != Mode.MODE_DIALOGUE:
		return

	# Typewriter effect
	if not _typewriter_complete and not _showing_choices:
		_typewriter_progress += delta * CHARS_PER_SECOND
		var chars_to_show: int = int(_typewriter_progress)
		if chars_to_show >= _full_text.length():
			_text_label.text = _full_text
			_typewriter_complete = true
		else:
			_text_label.text = _full_text.substr(0, chars_to_show)

	# Blinking advance indicator
	_arrow_timer += delta * ARROW_BLINK_SPEED
	_arrow_visible = fmod(_arrow_timer, 1.0) < 0.6
	if _typewriter_complete and not _showing_choices:
		_advance_indicator.visible = _arrow_visible
	else:
		_advance_indicator.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return

	# Block all input from propagating while dialogue/shop is active
	if event.is_pressed():
		get_viewport().set_input_as_handled()

	# Route input based on current mode
	if _current_mode == Mode.MODE_SHOP:
		_handle_shop_input(event)
		return

	if _current_mode == Mode.MODE_MESSAGE:
		_handle_message_input(event)
		return

	# Support canceling/skipping the dialogue immediately with B button or Escape
	if event.is_action_pressed("ui_cancel"):
		_close_dialogue()
		return

	# --- MODE_DIALOGUE input handling (unchanged) ---

	# Handle choice navigation
	if _showing_choices:
		if event.is_action_pressed("move_up"):
			_selected_choice = maxi(0, _selected_choice - 1)
			_update_choice_display()
		elif event.is_action_pressed("move_down"):
			_selected_choice = mini(_choices.size() - 1, _selected_choice + 1)
			_update_choice_display()
		elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			_select_choice()
		return

	# Handle text advance
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if not _typewriter_complete:
			# First press: fill text instantly
			_typewriter_complete = true
			_text_label.text = _full_text
		else:
			# Second press: advance to next line or end
			_advance_dialogue()


# ---------------------------------------------------------------------------
# Public API
# ---------------------------------------------------------------------------

## Opens the dialogue panel with a conversation for the given NPC.
func open_dialogue(npc_id: String, display_name: String, conversation: Dictionary) -> void:
	_npc_id = npc_id
	_npc_display_name = display_name.capitalize()
	_current_conversation = conversation
	_active = true
	show_conversation(conversation)


## Displays a conversation (used for initial open and chained conversations).
func show_conversation(conversation: Dictionary) -> void:
	_current_conversation = conversation
	_lines = conversation.get("lines", [])
	_current_line_index = 0
	_showing_choices = false
	_choices = conversation.get("choices", [])
	_selected_choice = 0

	_show_panel()
	_name_label.text = _npc_display_name

	if _lines.size() > 0:
		_show_line(_lines[0])
	else:
		_close_dialogue()


# ---------------------------------------------------------------------------
# Internal Flow
# ---------------------------------------------------------------------------

## Displays a single dialogue line with typewriter effect.
func _show_line(line_data: Dictionary) -> void:
	_full_text = line_data.get("text", "")
	_typewriter_progress = 0.0
	_typewriter_complete = false
	_text_label.text = ""
	_choice_container.visible = false
	_advance_indicator.visible = false


## Advances to the next line, shows choices, or ends dialogue.
func _advance_dialogue() -> void:
	_current_line_index += 1

	if _current_line_index < _lines.size():
		# More lines to show
		_show_line(_lines[_current_line_index])
	elif _choices.size() > 0:
		# Show branching choices
		_show_choices()
	else:
		# Conversation complete — apply effects and end
		_complete_conversation()


## Displays the choice list for the player to select from.
func _show_choices() -> void:
	_showing_choices = true
	_selected_choice = 0
	_text_label.text = ""
	_advance_indicator.visible = false

	# Clear old choice labels
	for child in _choice_container.get_children():
		child.queue_free()

	# Create choice labels
	for i: int in range(_choices.size()):
		var choice: Dictionary = _choices[i]
		var label := Label.new()
		label.text = "  %s" % choice.get("text", "...")
		label.add_theme_color_override("font_color", CHOICE_COLOR)
		_choice_container.add_child(label)

	_choice_container.visible = true
	# Wait a frame for children to be ready, then update display
	await get_tree().process_frame
	_update_choice_display()


## Updates the visual cursor on choices.
func _update_choice_display() -> void:
	var children := _choice_container.get_children()
	for i: int in range(children.size()):
		var label: Label = children[i] as Label
		if not label:
			continue
		var choice_text: String = _choices[i].get("text", "...")
		if i == _selected_choice:
			label.text = "> %s" % choice_text
			label.add_theme_color_override("font_color", CHOICE_SELECTED_COLOR)
		else:
			label.text = "  %s" % choice_text
			label.add_theme_color_override("font_color", CHOICE_COLOR)


## Handles the player selecting a choice.
func _select_choice() -> void:
	if _selected_choice < 0 or _selected_choice >= _choices.size():
		return

	var choice_data: Dictionary = _choices[_selected_choice]
	_showing_choices = false
	_choice_container.visible = false

	# Notify the dialogue manager about the choice
	DialogueManager.on_choice_selected(_selected_choice, choice_data)


## Called when a conversation completes without choices (or after a chain ends).
func _complete_conversation() -> void:
	# Apply effects for this conversation
	var conv_id: String = _current_conversation.get("_id", "")
	if not conv_id.is_empty():
		DialogueManager.apply_conversation_effects(conv_id)

	# Check if there's a "next" conversation to chain
	var next_id = _current_conversation.get("next", null)
	if next_id != null and next_id is String and not next_id.is_empty():
		# The manager will handle loading the next conversation
		# For now, just end — the manager calls show_conversation if needed
		pass

	_close_dialogue()


## Closes the dialogue panel and signals the manager.
func _close_dialogue() -> void:
	_active = false
	_hide_panel()
	DialogueManager.end_dialogue()


# ---------------------------------------------------------------------------
# UI Construction (built in code for portability)
# ---------------------------------------------------------------------------

## Builds the dialogue UI nodes programmatically.
func _build_ui() -> void:
	# Panel background
	_panel = Panel.new()
	_panel.position = Vector2(0, PANEL_Y)
	_panel.size = Vector2(PANEL_WIDTH, PANEL_HEIGHT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.gui_input.connect(_on_panel_gui_input)

	# Style the panel with a dark background and border
	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.border_color = BORDER_COLOR
	style.border_width_top = BORDER_WIDTH
	style.border_width_bottom = BORDER_WIDTH
	style.border_width_left = BORDER_WIDTH
	style.border_width_right = BORDER_WIDTH
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	_panel.add_theme_stylebox_override("panel", style)

	# NPC name label
	_name_label = Label.new()
	_name_label.position = Vector2(4, 2)
	_name_label.size = Vector2(PANEL_WIDTH - 8, 10)
	_name_label.add_theme_color_override("font_color", NAME_COLOR)
	_name_label.add_theme_font_size_override("font_size", 8)
	_name_label.text = ""
	_panel.add_child(_name_label)

	# Dialogue text label
	_text_label = Label.new()
	_text_label.position = Vector2(4, 14)
	_text_label.size = Vector2(PANEL_WIDTH - 12, 44)
	_text_label.add_theme_color_override("font_color", TEXT_COLOR)
	_text_label.add_theme_font_size_override("font_size", 8)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.text = ""
	_panel.add_child(_text_label)

	# Choice container
	_choice_container = VBoxContainer.new()
	_choice_container.position = Vector2(4, 14)
	_choice_container.size = Vector2(PANEL_WIDTH - 12, 48)
	_choice_container.visible = false
	_choice_container.add_theme_constant_override("separation", 1)
	_panel.add_child(_choice_container)

	# Advance indicator (blinking arrow)
	_advance_indicator = Label.new()
	_advance_indicator.position = Vector2(PANEL_WIDTH - 12, PANEL_HEIGHT - 12)
	_advance_indicator.size = Vector2(8, 10)
	_advance_indicator.text = "▼"
	_advance_indicator.add_theme_color_override("font_color", TEXT_COLOR)
	_advance_indicator.add_theme_font_size_override("font_size", 8)
	_advance_indicator.visible = false
	_panel.add_child(_advance_indicator)

	# Close button in the top right corner
	var close_btn := Button.new()
	close_btn.name = "CloseButton"
	close_btn.text = "x"
	close_btn.position = Vector2(PANEL_WIDTH - 14, 2)
	close_btn.size = Vector2(12, 12)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 8)
	
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color(0.3, 0.1, 0.1, 0.8)
	btn_style.border_color = Color(0.5, 0.2, 0.2, 1.0)
	btn_style.border_width_left = 1
	btn_style.border_width_right = 1
	btn_style.border_width_top = 1
	btn_style.border_width_bottom = 1
	close_btn.add_theme_stylebox_override("normal", btn_style)
	
	var btn_hover_style := StyleBoxFlat.new()
	btn_hover_style.bg_color = Color(0.5, 0.1, 0.1, 1.0)
	btn_hover_style.border_color = Color(0.8, 0.2, 0.2, 1.0)
	btn_hover_style.border_width_left = 1
	btn_hover_style.border_width_right = 1
	btn_hover_style.border_width_top = 1
	btn_hover_style.border_width_bottom = 1
	close_btn.add_theme_stylebox_override("hover", btn_hover_style)
	
	close_btn.pressed.connect(func():
		if _current_mode == Mode.MODE_MESSAGE:
			_close_message()
		else:
			_close_dialogue()
	)
	_panel.add_child(close_btn)

	add_child(_panel)


func _on_panel_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if _current_mode == Mode.MODE_SHOP:
			return
		if _current_mode == Mode.MODE_MESSAGE:
			_close_message()
			return
		if _showing_choices:
			return
		if not _typewriter_complete:
			_typewriter_complete = true
			_text_label.text = _full_text
		else:
			_advance_dialogue()


## Shows the dialogue panel.
func _show_panel() -> void:
	_panel.visible = true


## Hides the dialogue panel.
func _hide_panel() -> void:
	_panel.visible = false
	_choice_container.visible = false
	_advance_indicator.visible = false


# ---------------------------------------------------------------------------
# Shop Mode — Public API
# ---------------------------------------------------------------------------

## Opens the shop panel with a list of items for purchase.
## items: Array of Dictionaries, each with "name" (String), "price" (int), and optionally "description" (String).
## currency: The currency key to use (maps to PlayerStats property, e.g. "cash").
func show_shop(npc_id: String, npc_name: String, items: Array, currency: String = "cash") -> void:
	_current_mode = Mode.MODE_SHOP
	_shop_npc_id = npc_id
	_shop_items = items
	_shop_currency = currency
	_shop_selected_index = 0
	_shop_confirming = false
	_active = true

	# Hide dialogue panel if visible
	_hide_panel()

	# Set title
	_shop_title_label.text = "%s's Shop" % npc_name.capitalize()

	# Update balance display
	_update_shop_balance()

	# Populate item list
	_rebuild_shop_items()

	_show_shop_panel()

	# Pause game while shopping
	get_tree().paused = true


## Closes the shop and resets mode to dialogue.
func close_shop() -> void:
	_current_mode = Mode.MODE_DIALOGUE
	_shop_confirming = false
	_active = false
	_hide_shop_panel()
	get_tree().paused = false


# ---------------------------------------------------------------------------
# Message Mode — Public API
# ---------------------------------------------------------------------------

## Shows a simple one-line message (e.g. "This area is locked").
## Dismisses on interact/accept press.
func show_message(text: String) -> void:
	_current_mode = Mode.MODE_MESSAGE
	_active = true

	# Use the dialogue panel for simple messages
	_hide_shop_panel()
	_name_label.text = ""
	_text_label.text = text
	_typewriter_complete = true
	_full_text = text
	_showing_choices = false
	_choice_container.visible = false
	_advance_indicator.visible = true
	_show_panel()

	get_tree().paused = true


# ---------------------------------------------------------------------------
# Shop Mode — Input Handling
# ---------------------------------------------------------------------------

## Handles input while in shop mode.
func _handle_shop_input(event: InputEvent) -> void:
	if _shop_confirming:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
			_confirm_purchase()
		elif event.is_action_pressed("ui_cancel") or event.is_action_pressed("move_left"):
			_cancel_confirm()
		return

	if event.is_action_pressed("move_up"):
		_shop_selected_index = maxi(0, _shop_selected_index - 1)
		_update_shop_selection()
	elif event.is_action_pressed("move_down"):
		_shop_selected_index = mini(_shop_items.size() - 1, _shop_selected_index + 1)
		_update_shop_selection()
	elif event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_request_purchase()
	elif event.is_action_pressed("ui_cancel"):
		close_shop()


## Handles input while in message mode.
func _handle_message_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_close_message()


# ---------------------------------------------------------------------------
# Shop Mode — Internal
# ---------------------------------------------------------------------------

## Rebuilds the shop item list display.
func _rebuild_shop_items() -> void:
	# Clear existing children
	for child in _shop_item_container.get_children():
		child.queue_free()

	for i: int in range(_shop_items.size()):
		var item: Dictionary = _shop_items[i]
		var item_name: String = item.get("name", "???")
		var item_price: int = int(item.get("price", 0))
		var label := Label.new()
		label.text = "  %s - %d %s" % [item_name, item_price, _shop_currency]
		label.add_theme_color_override("font_color", CHOICE_COLOR)
		label.add_theme_font_size_override("font_size", 8)
		_shop_item_container.add_child(label)

	# Wait a frame then update selection highlight
	await get_tree().process_frame
	_update_shop_selection()


## Updates the visual selection cursor in the shop item list.
func _update_shop_selection() -> void:
	var children := _shop_item_container.get_children()
	for i: int in range(children.size()):
		var label: Label = children[i] as Label
		if not label:
			continue
		var item: Dictionary = _shop_items[i]
		var item_name: String = item.get("name", "???")
		var item_price: int = int(item.get("price", 0))
		if i == _shop_selected_index:
			label.text = "> %s - %d %s" % [item_name, item_price, _shop_currency]
			label.add_theme_color_override("font_color", CHOICE_SELECTED_COLOR)
		else:
			label.text = "  %s - %d %s" % [item_name, item_price, _shop_currency]
			label.add_theme_color_override("font_color", CHOICE_COLOR)


## Initiates a purchase confirmation for the selected item.
func _request_purchase() -> void:
	if _shop_items.is_empty():
		return
	var item: Dictionary = _shop_items[_shop_selected_index]
	var item_name: String = item.get("name", "???")
	var item_price: int = int(item.get("price", 0))
	_shop_confirming = true
	_shop_confirm_label.text = "Buy %s for %d %s? [Accept/Cancel]" % [item_name, item_price, _shop_currency]
	_shop_confirm_label.visible = true


## Confirms and executes the purchase.
func _confirm_purchase() -> void:
	var item: Dictionary = _shop_items[_shop_selected_index]
	var item_name: String = item.get("name", "???")
	var item_price: int = int(item.get("price", 0))

	var stats: PlayerStats = GameManager.player_stats
	if not stats:
		_shop_confirm_label.text = "Error: No player stats!"
		_shop_confirming = false
		return

	var player_balance: int = _get_player_balance(stats)

	if player_balance < item_price:
		_shop_confirm_label.text = "Not enough %s!" % _shop_currency
		_shop_confirming = false
		return

	if not stats.has_inventory_space(item_name):
		_shop_confirm_label.text = "Inventory full!"
		_shop_confirming = false
		return

	# Deduct currency
	_set_player_balance(stats, player_balance - item_price)

	# Add item to inventory
	stats.add_item(item_name)

	# Play purchase sound
	if AudioManager.has_method("play_sfx"):
		AudioManager.play_sfx("coin")

	_shop_confirm_label.text = "Purchased %s!" % item_name
	_shop_confirming = false

	# Update balance display
	_update_shop_balance()


## Cancels the purchase confirmation.
func _cancel_confirm() -> void:
	_shop_confirming = false
	_shop_confirm_label.visible = false


## Updates the balance label in the shop panel.
func _update_shop_balance() -> void:
	var stats: PlayerStats = GameManager.player_stats
	if stats:
		var balance: int = _get_player_balance(stats)
		_shop_balance_label.text = "Balance: %d %s" % [balance, _shop_currency]
	else:
		_shop_balance_label.text = "Balance: ? %s" % _shop_currency


## Gets the player's balance for the configured currency.
func _get_player_balance(stats: PlayerStats) -> int:
	if _shop_currency == "cash":
		return stats.cash
	# Extend here for other currencies if needed
	return stats.cash


## Sets the player's balance for the configured currency.
func _set_player_balance(stats: PlayerStats, value: int) -> void:
	if _shop_currency == "cash":
		stats.cash = value
		stats.stats_changed.emit()


# ---------------------------------------------------------------------------
# Message Mode — Internal
# ---------------------------------------------------------------------------

## Closes the message display and resets to dialogue mode.
func _close_message() -> void:
	_current_mode = Mode.MODE_DIALOGUE
	_active = false
	_hide_panel()
	get_tree().paused = false


# ---------------------------------------------------------------------------
# Shop UI Construction
# ---------------------------------------------------------------------------

## Builds the shop UI panel programmatically.
func _build_shop_ui() -> void:
	_shop_panel = Panel.new()
	_shop_panel.position = Vector2(0, PANEL_Y - 48)  # Taller panel, starts higher
	_shop_panel.size = Vector2(PANEL_WIDTH, PANEL_HEIGHT + 48)
	_shop_panel.mouse_filter = Control.MOUSE_FILTER_STOP

	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.border_color = BORDER_COLOR
	style.border_width_top = BORDER_WIDTH
	style.border_width_bottom = BORDER_WIDTH
	style.border_width_left = BORDER_WIDTH
	style.border_width_right = BORDER_WIDTH
	style.content_margin_left = 4.0
	style.content_margin_right = 4.0
	style.content_margin_top = 2.0
	style.content_margin_bottom = 2.0
	_shop_panel.add_theme_stylebox_override("panel", style)

	# Shop title (NPC name + "Shop")
	_shop_title_label = Label.new()
	_shop_title_label.position = Vector2(4, 2)
	_shop_title_label.size = Vector2(PANEL_WIDTH - 8, 10)
	_shop_title_label.add_theme_color_override("font_color", NAME_COLOR)
	_shop_title_label.add_theme_font_size_override("font_size", 8)
	_shop_title_label.text = "Shop"
	_shop_panel.add_child(_shop_title_label)

	# Balance label
	_shop_balance_label = Label.new()
	_shop_balance_label.position = Vector2(PANEL_WIDTH - 100, 2)
	_shop_balance_label.size = Vector2(96, 10)
	_shop_balance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_shop_balance_label.add_theme_color_override("font_color", TEXT_COLOR)
	_shop_balance_label.add_theme_font_size_override("font_size", 8)
	_shop_balance_label.text = ""
	_shop_panel.add_child(_shop_balance_label)

	# Item list container
	_shop_item_container = VBoxContainer.new()
	_shop_item_container.position = Vector2(4, 14)
	_shop_item_container.size = Vector2(PANEL_WIDTH - 12, 72)
	_shop_item_container.add_theme_constant_override("separation", 1)
	_shop_panel.add_child(_shop_item_container)

	# Confirm/status label at bottom
	_shop_confirm_label = Label.new()
	_shop_confirm_label.position = Vector2(4, PANEL_HEIGHT + 48 - 14)
	_shop_confirm_label.size = Vector2(PANEL_WIDTH - 8, 12)
	_shop_confirm_label.add_theme_color_override("font_color", CHOICE_SELECTED_COLOR)
	_shop_confirm_label.add_theme_font_size_override("font_size", 8)
	_shop_confirm_label.text = ""
	_shop_confirm_label.visible = false
	_shop_panel.add_child(_shop_confirm_label)

	# Close button in the top right corner of the shop
	var close_btn := Button.new()
	close_btn.name = "CloseButton"
	close_btn.text = "x"
	close_btn.position = Vector2(PANEL_WIDTH - 14, 2)
	close_btn.size = Vector2(12, 12)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.add_theme_font_size_override("font_size", 8)
	
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color(0.3, 0.1, 0.1, 0.8)
	btn_style.border_color = Color(0.5, 0.2, 0.2, 1.0)
	btn_style.border_width_left = 1
	btn_style.border_width_right = 1
	btn_style.border_width_top = 1
	btn_style.border_width_bottom = 1
	close_btn.add_theme_stylebox_override("normal", btn_style)
	
	var btn_hover_style := StyleBoxFlat.new()
	btn_hover_style.bg_color = Color(0.5, 0.1, 0.1, 1.0)
	btn_hover_style.border_color = Color(0.8, 0.2, 0.2, 1.0)
	btn_hover_style.border_width_left = 1
	btn_hover_style.border_width_right = 1
	btn_hover_style.border_width_top = 1
	btn_hover_style.border_width_bottom = 1
	close_btn.add_theme_stylebox_override("hover", btn_hover_style)
	
	close_btn.pressed.connect(close_shop)
	_shop_panel.add_child(close_btn)

	add_child(_shop_panel)


## Shows the shop panel.
func _show_shop_panel() -> void:
	_shop_panel.visible = true


## Hides the shop panel.
func _hide_shop_panel() -> void:
	_shop_panel.visible = false
	_shop_confirm_label.visible = false
