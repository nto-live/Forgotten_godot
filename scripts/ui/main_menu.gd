extends Control
## Main menu screen.

@onready var new_game_btn: Button = $VBoxContainer/NewGameButton
@onready var continue_btn: Button = $VBoxContainer/ContinueButton
@onready var cadillac_sprite: TextureRect = $CadillacSprite
@onready var charlie_sprite: TextureRect = $CharlieSprite

var _tire_marks: Array[ColorRect] = []
var _laying_rubber: bool = false
var _hue: float = 0.0
var _last_mark_x: float = 0.0


func _ready() -> void:
	new_game_btn.pressed.connect(_on_new_game)
	continue_btn.pressed.connect(_on_continue)
	
	# Disable continue if no save exists
	continue_btn.disabled = not FileAccess.file_exists(SaveManager.SAVE_PATH)
	
	# Set up focus neighbors for controller navigation (D-pad up/down)
	new_game_btn.focus_neighbor_bottom = new_game_btn.get_path_to(continue_btn)
	continue_btn.focus_neighbor_top = continue_btn.get_path_to(new_game_btn)
	
	# Grab focus on the first available button so controller input works
	if not continue_btn.disabled:
		continue_btn.grab_focus()
	else:
		new_game_btn.grab_focus()
	
	# Start the title screen animation sequence
	_start_title_animation()


func _unhandled_input(event: InputEvent) -> void:
	# If focus was lost, restore it on any joypad input
	if get_viewport().gui_get_focus_owner() == null:
		if event is InputEventJoypadButton or (event is InputEventJoypadMotion and abs(event.axis_value) > 0.5):
			if not continue_btn.disabled:
				continue_btn.grab_focus()
			else:
				new_game_btn.grab_focus()
			print("[MainMenu] Restored focus to: ", get_viewport().gui_get_focus_owner())

	if event.is_action_pressed("ui_accept") or event.is_action_pressed("interact") or (event is InputEventJoypadButton and event.button_index == 0 and event.pressed):
		var focused = get_viewport().gui_get_focus_owner()
		if focused == new_game_btn:
			print("[MainMenu] Controller activated New Game")
			get_viewport().set_input_as_handled()
			_on_new_game()
		elif focused == continue_btn:
			print("[MainMenu] Controller activated Continue")
			get_viewport().set_input_as_handled()
			_on_continue()


func _process(_delta: float) -> void:
	if not _laying_rubber or not cadillac_sprite:
		return
	
	# Spawn a mark every 4 pixels of travel
	var car_x := cadillac_sprite.position.x
	if abs(car_x - _last_mark_x) >= 4.0:
		_spawn_rainbow_mark(car_x)
		_last_mark_x = car_x


## Title screen animation: Charlie walks to the Cadillac, gets in, drives off.
func _start_title_animation() -> void:
	if not cadillac_sprite or not charlie_sprite:
		return
	
	# Clean up old tire marks
	_clear_tire_marks()
	_laying_rubber = false
	
	var screen_width := get_viewport_rect().size.x
	var car_y := cadillac_sprite.position.y
	
	# Park the Cadillac at center-bottom, Charlie starts off-screen left
	cadillac_sprite.position.x = (screen_width - cadillac_sprite.size.x) / 2.0
	charlie_sprite.position.x = -charlie_sprite.size.x
	charlie_sprite.position.y = car_y - 16.0
	charlie_sprite.visible = true
	
	# Phase 1: Charlie walks toward the Cadillac
	var walk_target_x := cadillac_sprite.position.x + 8.0
	var tween := create_tween()
	tween.tween_property(charlie_sprite, "position:x", walk_target_x, 3.0)
	
	# Phase 2: Charlie gets in (disappears, brief pause)
	tween.tween_callback(_charlie_enters_car)
	tween.tween_interval(0.6)
	
	# Phase 3: Start laying rainbow rubber and drive off
	tween.tween_callback(_start_laying_rubber)
	tween.tween_property(cadillac_sprite, "position:x", screen_width + cadillac_sprite.size.x, 4.0)
	tween.tween_callback(_stop_laying_rubber)
	
	# Phase 4: Loop — reset and repeat
	tween.tween_interval(1.5)
	tween.tween_callback(_start_title_animation)


func _charlie_enters_car() -> void:
	charlie_sprite.visible = false


func _start_laying_rubber() -> void:
	_laying_rubber = true
	_hue = 0.0
	_last_mark_x = cadillac_sprite.position.x


func _stop_laying_rubber() -> void:
	_laying_rubber = false


## Spawn a pair of rainbow tire marks at the car's current rear position.
func _spawn_rainbow_mark(car_x: float) -> void:
	var car_size := cadillac_sprite.size
	var car_y := cadillac_sprite.position.y
	# Rear axle roughly at 20% from the left of the car sprite
	var rear_x := car_x + car_size.x * 0.2
	var tire_y := car_y + car_size.y - 2.0
	
	var color := Color.from_hsv(_hue, 0.9, 0.95, 0.8)
	_hue = fmod(_hue + 0.04, 1.0)
	
	# Two tire tracks (left and right rear tires) — wide, top-down view
	for offset in [-5.0, 5.0]:
		var mark := ColorRect.new()
		mark.size = Vector2(6, 5)
		mark.position = Vector2(rear_x, tire_y + offset)
		mark.color = color
		add_child(mark)
		# Place behind the car sprite
		move_child(mark, cadillac_sprite.get_index())
		_tire_marks.append(mark)


## Remove all tire mark nodes.
func _clear_tire_marks() -> void:
	for mark in _tire_marks:
		if is_instance_valid(mark):
			mark.queue_free()
	_tire_marks.clear()


func _on_new_game() -> void:
	SaveManager.delete_save()
	GameManager.clear_session_state()
	_reset_all_state()
	GameManager.change_scene(GameConfig.SCENE_PARK_OVERWORLD)


func _reset_all_state() -> void:
	# Reset all autoload state for a clean new game
	RelationshipTracker.load_save_data({})
	DialogueManager.load_save_data({"conversation_history": {}, "quests": {}})
	BanditInvasion.reset_state()
	if GameManager.player_stats:
		GameManager.player_stats.reset_stats()
	# Reset story state
	StoryManager.route_affinity = 0
	StoryManager.flags.clear()
	# Reset region unlock state
	OverworldRegionManager.unlocked_regions = ["park"]
	OverworldRegionManager.current_region_id = "park"
	# Clear saved position/cell metadata
	if GameManager.has_meta("saved_overworld_position"):
		GameManager.remove_meta("saved_overworld_position")
	if GameManager.has_meta("saved_overworld_cell"):
		GameManager.remove_meta("saved_overworld_cell")
	if GameManager.has_meta("stats_tracking"):
		GameManager.remove_meta("stats_tracking")


func _on_continue() -> void:
	GameManager.change_scene(GameConfig.SCENE_OVERWORLD)

