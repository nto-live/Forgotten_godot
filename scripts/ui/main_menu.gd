extends Control
## Main menu screen.

@onready var new_game_btn: Button = $VBoxContainer/NewGameButton
@onready var continue_btn: Button = $VBoxContainer/ContinueButton
@onready var quit_btn: Button = $VBoxContainer/QuitButton
@onready var cadillac_sprite: TextureRect = $CadillacSprite
@onready var charlie_sprite: TextureRect = $CharlieSprite


func _ready() -> void:
	new_game_btn.pressed.connect(_on_new_game)
	continue_btn.pressed.connect(_on_continue)
	quit_btn.pressed.connect(_on_quit)
	
	# Disable continue if no save exists
	continue_btn.disabled = not FileAccess.file_exists(SaveManager.SAVE_PATH)
	
	# Start the title screen animation sequence
	_start_title_animation()


## Title screen animation: Charlie walks to the Cadillac, gets in, drives around.
func _start_title_animation() -> void:
	if not cadillac_sprite or not charlie_sprite:
		return
	
	var screen_width := get_viewport_rect().size.x
	var car_y := cadillac_sprite.position.y
	
	# Park the Cadillac at center-bottom, Charlie starts off-screen left
	cadillac_sprite.position.x = (screen_width - cadillac_sprite.size.x) / 2.0
	charlie_sprite.position.x = -charlie_sprite.size.x
	charlie_sprite.position.y = car_y - 16.0  # Slightly above car (walking on ground)
	charlie_sprite.visible = true
	
	# Phase 1: Charlie walks toward the Cadillac
	var walk_target_x := cadillac_sprite.position.x + 8.0  # Near driver side
	var tween := create_tween()
	tween.tween_property(charlie_sprite, "position:x", walk_target_x, 3.0)
	
	# Phase 2: Charlie gets in (disappears, brief pause)
	tween.tween_callback(_charlie_enters_car)
	tween.tween_interval(0.6)
	
	# Phase 3: Drive off to the right
	tween.tween_property(cadillac_sprite, "position:x", screen_width + cadillac_sprite.size.x, 4.0)
	
	# Phase 4: Loop — reset and repeat
	tween.tween_interval(1.5)
	tween.tween_callback(_start_title_animation)


func _charlie_enters_car() -> void:
	charlie_sprite.visible = false


func _on_new_game() -> void:
	SaveManager.delete_save()
	GameManager.clear_session_state()
	_reset_all_state()
	GameManager.change_scene(GameConfig.SCENE_OVERWORLD)


func _reset_all_state() -> void:
	# Reset all autoload state for a clean new game
	RelationshipTracker.load_save_data({})
	DialogueManager.load_save_data({"conversation_history": {}, "quests": {}})
	BanditInvasion.reset_state()
	if GameManager.player_stats:
		GameManager.player_stats.reset_stats()
	# Clear saved position/cell metadata
	if GameManager.has_meta("saved_overworld_position"):
		GameManager.remove_meta("saved_overworld_position")
	if GameManager.has_meta("saved_overworld_cell"):
		GameManager.remove_meta("saved_overworld_cell")
	if GameManager.has_meta("stats_tracking"):
		GameManager.remove_meta("stats_tracking")


func _on_continue() -> void:
	GameManager.change_scene(GameConfig.SCENE_OVERWORLD)


func _on_quit() -> void:
	get_tree().quit()
