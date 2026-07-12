# scenes/secrets/serene_house.gd
# Serene House — a hidden peaceful interior found in the Park region.
# Contains unique NPCs and lore items.
extends Node2D

signal gifts_completed

@export var location_id: String = "serene_house"
@export var display_name: String = "Serene House"
@export var region: String = "park"

## Positions
@export var player_spawn_position: Vector2 = Vector2(160, 200)
@export var woman_position: Vector2 = Vector2(100, 100)
@export var dog_a_position: Vector2 = Vector2(140, 130)
@export var dog_b_position: Vector2 = Vector2(180, 130)

## State — determined once on entry, immutable for the visit duration
var _is_gathering_state: bool = false
var _gifts_granted_this_session: bool = false
var _is_first_visit: bool = true

## Per-NPC gift delivery tracking
var _npc_gifts_delivered: Dictionary = {
	"woman": false,
	"dog_a": false,
	"dog_b": false,
}

const WOMAN_GIFT_ITEM := "serene_house_woman_gift"
const DOG_A_GIFT_ITEM := "serene_house_dog_a_gift"
const DOG_B_GIFT_ITEM := "serene_house_dog_b_gift"

const TRUSTED_THRESHOLD := 3

## Notification display constants
const NOTIFICATION_DISPLAY_DURATION := 2.5
const NOTIFICATION_FADE_DURATION := 0.4
const NOTIFICATION_PANEL_WIDTH := 200.0
const NOTIFICATION_PANEL_HEIGHT := 48.0
const NOTIFICATION_PANEL_MARGIN := 8.0

## Notification display state
var _notification_layer: CanvasLayer = null
var _notification_panel: PanelContainer = null
var _notification_icon: TextureRect = null
var _notification_label: Label = null
var _notification_timer: Timer = null
var _notification_queue: Array = []
var _notification_showing := false


func _ready() -> void:
	_load_visit_state()
	_determine_state()
	if _is_gathering_state:
		_setup_gathering_state()
	else:
		_setup_empty_state()


## Queries save data (via GameManager meta) to determine if this is the first visit
## and restore gift tracking state.
## Note: _gifts_granted_this_session resets to false on new game session (Req 6.6).
## The "serene_house_gifts_granted" key in save data tracks whether gifts were ever
## granted, but per-session the flag always starts fresh.
func _load_visit_state() -> void:
	if GameManager.has_meta("serene_house_first_visit_done"):
		_is_first_visit = not GameManager.get_meta("serene_house_first_visit_done")
	else:
		_is_first_visit = true

	# _gifts_granted_this_session resets per session (Req 6.6) — defaults to false.
	# On a fresh load/new game, the key is absent or session starts fresh.
	_gifts_granted_this_session = false


## Queries RelationshipTracker for all three NPC values and determines
## whether to enter Gathering State or Empty State.
## State is evaluated once on entry and does not change during the visit.
func _determine_state() -> void:
	var tracker = get_node_or_null("/root/RelationshipTracker")
	if tracker == null:
		push_warning("SereneHouse: RelationshipTracker autoload unavailable. Defaulting to Empty State.")
		_is_gathering_state = false
		return

	var woman_val: int = tracker.get_relationship("woman")
	var dog_a_val: int = tracker.get_relationship("dog_a")
	var dog_b_val: int = tracker.get_relationship("dog_b")

	_is_gathering_state = (
		woman_val >= TRUSTED_THRESHOLD
		and dog_a_val >= TRUSTED_THRESHOLD
		and dog_b_val >= TRUSTED_THRESHOLD
	)


## Sets up the Empty State: hides all NPC nodes and places the player at
## the spawn position. Player movement remains enabled.
func _setup_empty_state() -> void:
	# Hide all NPC sprites
	var woman_node := get_node_or_null("Woman")
	var dog_a_node := get_node_or_null("Dog_A")
	var dog_b_node := get_node_or_null("Dog_B")

	if woman_node:
		woman_node.visible = false
	if dog_a_node:
		dog_a_node.visible = false
	if dog_b_node:
		dog_b_node.visible = false

	# Place the player at the designated spawn position
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player: Node2D = players[0]
		player.global_position = player_spawn_position


## Gathering State: show Woman, Dog_A, Dog_B at their designated positions.
## Starts a 1-second timer that triggers the greeting dialogue.
func _setup_gathering_state() -> void:
	var woman_node := get_node_or_null("Woman")
	var dog_a_node := get_node_or_null("Dog_A")
	var dog_b_node := get_node_or_null("Dog_B")

	if woman_node:
		woman_node.position = woman_position
		woman_node.visible = true
	if dog_a_node:
		dog_a_node.position = dog_a_position
		dog_a_node.visible = true
	if dog_b_node:
		dog_b_node.position = dog_b_position
		dog_b_node.visible = true

	# Start a 1-second one-shot timer that triggers the greeting dialogue
	var greeting_timer := Timer.new()
	greeting_timer.wait_time = 1.0
	greeting_timer.one_shot = true
	greeting_timer.timeout.connect(_start_greeting_dialogue)
	add_child(greeting_timer)
	greeting_timer.start()


## Starts the greeting dialogue via DialogueManager.
## Selects first_visit_greeting or return_greeting based on _is_first_visit.
## Connects to dialogue_ended to trigger gift-giving after dialogue completes.
func _start_greeting_dialogue() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr == null:
		push_warning("SereneHouse: DialogueManager unavailable. Skipping dialogue.")
		_grant_gifts()
		return

	# Connect to dialogue_ended signal to trigger gifts after dialogue completes.
	# Use CONNECT_ONE_SHOT so it auto-disconnects after firing once.
	if not dialogue_mgr.dialogue_ended.is_connected(_on_dialogue_ended):
		dialogue_mgr.dialogue_ended.connect(_on_dialogue_ended, CONNECT_ONE_SHOT)

	# Start dialogue — DialogueManager will select the best conversation based on
	# the condition system. first_visit_greeting has condition
	# "not_quest_complete_serene_house_first_visit" (priority 2), and return_greeting
	# has no condition (priority 1). So first_visit_greeting is chosen when the quest
	# is not complete, and return_greeting is the fallback.
	var started := dialogue_mgr.start_dialogue("serene_house_woman")
	if not started:
		push_warning("SereneHouse: Failed to start greeting dialogue.")
		# Disconnect the signal since dialogue didn't start
		if dialogue_mgr.dialogue_ended.is_connected(_on_dialogue_ended):
			dialogue_mgr.dialogue_ended.disconnect(_on_dialogue_ended)
		# Proceed to gifts even if dialogue fails
		_grant_gifts()


## Called when DialogueManager emits dialogue_ended after the greeting dialogue.
func _on_dialogue_ended(_npc_id: String) -> void:
	_grant_gifts()


## Grants gifts from Woman, Dog_A, and Dog_B.
## Iterates over each NPC gift, attempts to add it via InventoryManager,
## and tracks delivery per-NPC. Skips if gifts were already granted this session.
func _grant_gifts() -> void:
	# Skip entirely if gifts were already granted this session (Req 5.5, 6.4)
	if _gifts_granted_this_session:
		return

	var inventory_mgr = get_node_or_null("/root/InventoryManager")
	if inventory_mgr == null:
		push_warning("SereneHouse: InventoryManager unavailable. Cannot grant gifts.")
		return

	# Define the NPC-to-gift mapping
	var gift_sequence: Array[Dictionary] = [
		{"npc_id": "woman", "item_id": WOMAN_GIFT_ITEM},
		{"npc_id": "dog_a", "item_id": DOG_A_GIFT_ITEM},
		{"npc_id": "dog_b", "item_id": DOG_B_GIFT_ITEM},
	]

	for gift_entry in gift_sequence:
		var npc_id: String = gift_entry["npc_id"]
		var item_id: String = gift_entry["item_id"]

		# Skip if this NPC's gift was already delivered
		if _npc_gifts_delivered.get(npc_id, false):
			continue

		# Attempt to add the item via InventoryManager.
		# add_item() currently returns void (always succeeds). We call it and
		# then verify the item was added by checking has_item(). This handles
		# the case where a future implementation might reject the addition
		# (e.g., inventory full).
		inventory_mgr.add_item(item_id)
		var success: bool = inventory_mgr.has_item(item_id)

		if success:
			_npc_gifts_delivered[npc_id] = true
			_show_item_notification(item_id)
		else:
			# Inventory full or item not added — show failure notification (Req 5.6)
			_show_gift_failed_notification(item_id)

	# After all three attempts, check if all were delivered
	var all_delivered: bool = (
		_npc_gifts_delivered.get("woman", false)
		and _npc_gifts_delivered.get("dog_a", false)
		and _npc_gifts_delivered.get("dog_b", false)
	)

	if all_delivered:
		_gifts_granted_this_session = true
		# Persist gift tracking state to GameManager meta (Req 6.6, 7.4).
		# SaveManager reads these from GameManager meta in _gather_world_progression_data().
		GameManager.set_meta("serene_house_gifts_granted", true)
		GameManager.set_meta("serene_house_first_visit_done", true)
		gifts_completed.emit()


# ---------------------------------------------------------------------------
# Item Notification Display
# ---------------------------------------------------------------------------


## Displays an item-received notification showing the item name and icon for at
## least 2 seconds. Retrieves item data from ItemDatabase via the item_id.
func _show_item_notification(item_id: String) -> void:
	var item_name := item_id  # Fallback to raw id if lookup fails
	var item_icon: Texture2D = null

	var item_db = get_node_or_null("/root/ItemDatabase")
	if item_db and item_db.has_method("get_item"):
		var item_data = item_db.get_item(item_id)
		if item_data:
			item_name = item_data.name if item_data.name != "" else item_id
			item_icon = item_data.icon

	_queue_notification(item_name, item_icon, false)


## Displays a failure notification when the inventory is full and a gift
## cannot be received.
func _show_gift_failed_notification(item_id: String) -> void:
	var item_name := item_id
	var item_icon: Texture2D = null

	var item_db = get_node_or_null("/root/ItemDatabase")
	if item_db and item_db.has_method("get_item"):
		var item_data = item_db.get_item(item_id)
		if item_data:
			item_name = item_data.name if item_data.name != "" else item_id
			item_icon = item_data.icon

	_queue_notification(item_name, item_icon, true)


## Adds a notification entry to the queue. If nothing is currently showing,
## immediately displays it.
func _queue_notification(item_name: String, icon: Texture2D, is_failure: bool) -> void:
	_notification_queue.append({
		"name": item_name,
		"icon": icon,
		"is_failure": is_failure,
	})
	if not _notification_showing:
		_display_next_notification()


## Displays the next queued notification, building the UI layer on first use.
func _display_next_notification() -> void:
	if _notification_queue.is_empty():
		_notification_showing = false
		return

	_notification_showing = true
	var entry: Dictionary = _notification_queue.pop_front()

	if _notification_layer == null:
		_build_notification_ui()

	# Configure content based on success or failure
	if entry.is_failure:
		_notification_label.text = "Inventory full! Could not receive: " + entry.name
		_notification_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	else:
		_notification_label.text = "Received: " + entry.name
		_notification_label.add_theme_color_override("font_color", Color(0.9, 1.0, 0.9))

	if entry.icon:
		_notification_icon.texture = entry.icon
		_notification_icon.visible = true
	else:
		_notification_icon.visible = false

	_notification_panel.modulate.a = 1.0
	_notification_layer.visible = true

	# Timer holds display for >= 2 seconds (NOTIFICATION_DISPLAY_DURATION = 2.5s)
	if _notification_timer == null:
		_notification_timer = Timer.new()
		_notification_timer.one_shot = true
		_notification_timer.timeout.connect(_on_notification_display_timeout)
		add_child(_notification_timer)

	_notification_timer.wait_time = NOTIFICATION_DISPLAY_DURATION
	_notification_timer.start()


## Called after the display duration expires. Fades out then shows next queued.
func _on_notification_display_timeout() -> void:
	var tween := create_tween()
	tween.tween_property(_notification_panel, "modulate:a", 0.0, NOTIFICATION_FADE_DURATION)
	tween.tween_callback(_on_notification_fade_complete)


## Called when the fade-out completes. Hides UI and shows next queued notification.
func _on_notification_fade_complete() -> void:
	_notification_layer.visible = false
	_notification_showing = false
	if not _notification_queue.is_empty():
		_display_next_notification()


## Builds the notification UI: CanvasLayer with a PanelContainer holding an
## HBoxContainer with a TextureRect (icon) and Label (item name).
func _build_notification_ui() -> void:
	_notification_layer = CanvasLayer.new()
	_notification_layer.layer = 80
	_notification_layer.name = "ItemNotificationLayer"
	add_child(_notification_layer)

	var container := Control.new()
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notification_layer.add_child(container)

	_notification_panel = PanelContainer.new()
	_notification_panel.custom_minimum_size = Vector2(NOTIFICATION_PANEL_WIDTH, NOTIFICATION_PANEL_HEIGHT)
	_notification_panel.size = Vector2(NOTIFICATION_PANEL_WIDTH, NOTIFICATION_PANEL_HEIGHT)
	# Center horizontally near the bottom of the screen
	_notification_panel.position = Vector2(
		(320.0 - NOTIFICATION_PANEL_WIDTH) / 2.0,
		180.0 - NOTIFICATION_PANEL_HEIGHT - NOTIFICATION_PANEL_MARGIN
	)
	_notification_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Style the panel with a dark background and soft blue border
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.14, 0.92)
	style.border_color = Color(0.4, 0.6, 0.9, 0.7)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(6)
	_notification_panel.add_theme_stylebox_override("panel", style)
	container.add_child(_notification_panel)

	var hbox := HBoxContainer.new()
	hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_theme_constant_override("separation", 6)
	_notification_panel.add_child(hbox)

	_notification_icon = TextureRect.new()
	_notification_icon.custom_minimum_size = Vector2(32, 32)
	_notification_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_notification_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_notification_icon)

	_notification_label = Label.new()
	_notification_label.add_theme_font_size_override("font_size", 8)
	_notification_label.add_theme_color_override("font_color", Color(0.9, 1.0, 0.9))
	_notification_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	_notification_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notification_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notification_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hbox.add_child(_notification_label)

	_notification_layer.visible = false


## Called when a body enters the exit Area2D. Transitions the player back
## to the Park overworld scene and positions them at the SecretLocation coordinates.
func _on_exit_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	# If dialogue is currently active, close it gracefully
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr._active_npc_id != "":
		dialogue_mgr.end_dialogue()

	# Save the SecretLocation position so the overworld places the player there.
	# The SecretLocation for serene_house is beyond the top barrier, through the
	# hidden gap. Place the player just above the hedge line near the gap entrance.
	var secret_location_position := Vector2(712, -10)
	GameManager.set_meta("saved_overworld_position", secret_location_position)

	# Transition back to the Park overworld scene
	GameManager.change_scene(GameConfig.SCENE_PARK_OVERWORLD)
