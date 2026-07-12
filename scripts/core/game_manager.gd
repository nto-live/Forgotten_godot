extends Node
## Central game manager. Persists across scenes via autoload.

# Global NPC type hierarchy preloads to resolve compilation dependencies at startup
const NPCBaseScript = preload("res://scripts/npc/npc_base.gd")
const ShopInventoryEntryScript = preload("res://scripts/npc/shop_inventory_entry.gd")
const ShopkeeperNPCScript = preload("res://scripts/npc/shopkeeper_npc.gd")
const ProceduralNPCScript = preload("res://scripts/npc/procedural_npc.gd")

signal scene_changed(scene_name: String)
signal game_paused(paused: bool)

const PLAYER_STATE_META := "_session_player_state"

var player_stats: PlayerStats = null
var is_paused := false

# --- Multi-region system state ---
var current_region_id: String = "city_center"  ## Mirrors OverworldRegionManager
var current_leg_id: String = ""  ## Mirrors LegManager
var region_state: Dictionary = {}  ## Per-region state (threat_color, last_screen, etc.)
var recruited_allies: Array[String] = []  ## List of recruited ally npc_ids
var collected_overworld_items: Array[String] = [] ## List of collected overworld item IDs
var collected_defensive_items: Array[String] = [] ## List of collected defensive item IDs

var win_state: Dictionary = {
	"kill_path_achieved": false,
	"befriend_path_achieved": false
}

func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# The engine's WndProc-level Alt+Enter handler can switch to exclusive
	# fullscreen before GDScript runs. Connect to the window's size_changed
	# signal for faster detection than _process polling.
	get_window().size_changed.connect(_on_window_size_changed)
	
	# Verify PlaceDatabase loading
	var test_place = PlaceDatabase.get_place(500)
	print("[GameManager] Verification: Loaded Place #500: ", test_place)
	var random_place = PlaceDatabase.get_random_place()
	print("[GameManager] Verification: Random Place query: ", random_place)


func _process(_delta: float) -> void:
	# Safety net: the Godot engine's built-in Alt+Enter handler (WndProc level)
	# switches to MODE_EXCLUSIVE_FULLSCREEN before GDScript can intercept it.
	# Exclusive fullscreen crashes the Vulkan/D3D12 driver on some GPUs.
	# Downgrade to borderless fullscreen immediately if detected.
	var window := get_window()
	if window and window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		window.mode = Window.MODE_FULLSCREEN


func _force_borderless_fullscreen() -> void:
	var window := get_window()
	if window and window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		window.mode = Window.MODE_FULLSCREEN


func _notification(what: int) -> void:
	# Catch the window focus-in that happens after the WndProc Alt+Enter switch.
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		var window := get_window()
		if window and window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
			window.mode = Window.MODE_FULLSCREEN


func _input(event: InputEvent) -> void:
	# Alt+Enter toggles fullscreen. Using _input (not _unhandled_input) so we
	# catch it before GUI buttons consume Enter as ui_accept.
	if event is InputEventKey and event.pressed and not event.echo:
		if (event.keycode == KEY_ENTER or event.physical_keycode == KEY_ENTER) and event.alt_pressed:
			call_deferred("_toggle_fullscreen")
			get_viewport().set_input_as_handled()
			return


func _toggle_fullscreen() -> void:
	var window := get_window()
	if window.mode == Window.MODE_FULLSCREEN or window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		window.mode = Window.MODE_WINDOWED
	else:
		window.mode = Window.MODE_FULLSCREEN


func _on_window_size_changed() -> void:
	# Fires when the engine's WndProc switches to exclusive fullscreen.
	# Downgrade immediately — this is faster than waiting for _process.
	var window := get_window()
	if window and window.mode == Window.MODE_EXCLUSIVE_FULLSCREEN:
		window.mode = Window.MODE_FULLSCREEN


func _on_node_added(node: Node) -> void:
	if node is PlayerStats:
		player_stats = node
		# Re-apply state captured before the last scene transition so picked-up
		# items, XP, HP, etc. survive scene changes.
		_apply_captured_player_state(node)


func pause_game() -> void:
	is_paused = true
	get_tree().paused = true
	game_paused.emit(true)


func resume_game() -> void:
	is_paused = false
	get_tree().paused = false
	game_paused.emit(false)


func toggle_pause() -> void:
	if is_paused:
		resume_game()
	else:
		pause_game()


func change_scene(scene_path: String) -> void:
	is_paused = false
	get_tree().paused = false
	# Capture live player state so the next scene's fresh PlayerStats node
	# inherits it instead of starting at default values.
	_capture_player_state()
	get_tree().change_scene_to_file(scene_path)
	scene_changed.emit(scene_path)


func clear_session_state() -> void:
	## Drops any captured player state. Call on New Game to ensure a clean slate.
	if has_meta(PLAYER_STATE_META):
		remove_meta(PLAYER_STATE_META)


func _capture_player_state() -> void:
	if not is_instance_valid(player_stats):
		return
	set_meta(PLAYER_STATE_META, {
		"level": player_stats.level,
		"xp": player_stats.xp,
		"xp_to_next_level": player_stats.xp_to_next_level,
		"life": player_stats.life,
		"max_life": player_stats.max_life,
		"ammo": player_stats.ammo,
		"max_ammo": player_stats.max_ammo,
		"cash": player_stats.cash,
		"inventory": player_stats.inventory.duplicate(),
		"has_flour_bag": player_stats.has_flour_bag,
	})


func _apply_captured_player_state(stats: PlayerStats) -> void:
	if not has_meta(PLAYER_STATE_META):
		return
	var data: Dictionary = get_meta(PLAYER_STATE_META)
	stats.level = data.get("level", stats.level)
	stats.xp = data.get("xp", stats.xp)
	stats.xp_to_next_level = data.get("xp_to_next_level", stats.xp_to_next_level)
	stats.max_life = data.get("max_life", stats.max_life)
	stats.life = mini(data.get("life", stats.life), stats.max_life)
	stats.max_ammo = data.get("max_ammo", stats.max_ammo)
	stats.ammo = mini(data.get("ammo", stats.ammo), stats.max_ammo)
	stats.cash = data.get("cash", stats.cash)
	stats.has_flour_bag = data.get("has_flour_bag", stats.has_flour_bag)
	var inv = data.get("inventory", [])
	stats.inventory.clear()
	for item in inv:
		stats.inventory.append(str(item))
	stats.stats_changed.emit()


func save_progress() -> void:
	SaveManager.save_game()


func quit_game() -> void:
	save_progress()
	get_tree().quit()


# --- Multi-region ally & threat helpers ---

func spawn_recruited_allies(player: Node2D) -> void:
	## Instantiates recruited ally scenes near the player.
	for npc_id in recruited_allies:
		var scene_path := "res://scenes/allies/%s.tscn" % npc_id
		if not ResourceLoader.exists(scene_path):
			push_warning("GameManager: ally scene not found: %s" % scene_path)
			continue
		var ally_scene: PackedScene = load(scene_path)
		var ally_instance: Node2D = ally_scene.instantiate()
		# Place ally near the player with a small offset to avoid overlap.
		var offset := Vector2(randf_range(-32, 32), randf_range(-32, 32))
		ally_instance.global_position = player.global_position + offset
		player.get_parent().add_child(ally_instance)


func recruit_ally(npc_id: String) -> void:
	## Adds an ally to recruited_allies if not already present.
	if npc_id not in recruited_allies:
		recruited_allies.append(npc_id)


func is_ally_recruited(npc_id: String) -> bool:
	## Checks if an ally is recruited.
	return npc_id in recruited_allies


func get_region_threat_color(region_id: String) -> String:
	## Returns the threat color for a region, or empty string if unset.
	if region_id in region_state and "threat_color" in region_state[region_id]:
		return region_state[region_id]["threat_color"]
	return ""


func set_region_threat_color(region_id: String, color: String) -> void:
	## Sets the threat color for a given region.
	if region_id not in region_state:
		region_state[region_id] = {}
	region_state[region_id]["threat_color"] = color


# --- Win Conditions & Endings ---

func check_befriend_condition() -> bool:
	## Checks if player relationship with final maestro is bonded (value >= 5)
	var relationship_value := RelationshipTracker.get_relationship("final_maestro")
	return relationship_value >= 5


func trigger_kill_ending() -> void:
	## Triggers the combat defeat win path
	win_state["kill_path_achieved"] = true
	save_progress()
	change_scene("res://scenes/endings/ending_kill.tscn")


func trigger_befriend_ending() -> void:
	## Triggers the social befriend win path
	win_state["befriend_path_achieved"] = true
	save_progress()
	change_scene("res://scenes/endings/ending_befriend.tscn")
