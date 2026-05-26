extends CanvasLayer
## Shown when the player dies. Offers Retry (restart level with full HP/ammo)
## or Main Menu (return to title screen).

@onready var retry_btn: Button = $CenterContainer/VBoxContainer/RetryButton
@onready var menu_btn: Button = $CenterContainer/VBoxContainer/MenuButton


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	if retry_btn:
		retry_btn.pressed.connect(_on_retry)
	if menu_btn:
		menu_btn.pressed.connect(_on_menu)


func show_defeat() -> void:
	visible = true
	get_tree().paused = true
	# Focus the retry button so the player can press Enter immediately
	if retry_btn:
		retry_btn.grab_focus()


func _on_retry() -> void:
	visible = false
	get_tree().paused = false
	
	# Reset player stats to full health and ammo before reloading
	var stats := GameManager.player_stats
	if stats:
		stats.life = stats.max_life
		stats.ammo = stats.max_ammo
	
	# Clear any captured session state so the fresh stats stick
	if GameManager.has_meta(GameManager.PLAYER_STATE_META):
		GameManager.remove_meta(GameManager.PLAYER_STATE_META)
	
	# Reload the current level from scratch
	get_tree().reload_current_scene()


func _on_menu() -> void:
	visible = false
	get_tree().paused = false
	
	# Clear session state so returning to menu is clean
	if GameManager.has_meta(GameManager.PLAYER_STATE_META):
		GameManager.remove_meta(GameManager.PLAYER_STATE_META)
	
	GameManager.change_scene(GameConfig.SCENE_MAIN_MENU)
