extends Node
## Instant flee from side-scrolling missions.
## Autoloaded as FleePrompt. Press Q (keyboard) or Right Stick Click (controller)
## to immediately exit the current encounter/level and return to the overworld.
## Fleeing forfeits wave progress but preserves collected items/XP/cash.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("flee"):
		_try_flee()
		get_viewport().set_input_as_handled()


func _try_flee() -> void:
	# Only allow fleeing in side-scroller levels (check for LevelController in tree)
	var level_node := get_tree().get_first_node_in_group("level")
	if not level_node:
		return
	# Don't flee if already paused (pause menu open, defeat screen, etc.)
	if GameManager.is_paused:
		return
	# Immediately return to overworld — player state is preserved
	# by GameManager.change_scene's _capture_player_state() call.
	GameManager.change_scene(GameConfig.SCENE_OVERWORLD)
