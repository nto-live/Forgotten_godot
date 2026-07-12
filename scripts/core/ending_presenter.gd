extends Node
## Orchestrates the ending presentation flow after the Final Boss encounter.
## Call trigger_ending() after the Final Boss encounter resolves.

signal ending_complete

const ENDING_SCREEN_PATH := "res://scenes/endings/ending_screen.tscn"

var _ending_result = null


## Triggers the full ending sequence: calculate → cutscene → ending screen → credits.
func trigger_ending() -> void:
	# Calculate the ending
	var calculator = get_node_or_null("/root/EndingCalculator")
	if not calculator:
		push_warning("EndingPresenter: EndingCalculator not found.")
		ending_complete.emit()
		return

	_ending_result = calculator.calculate_ending()

	# Play ending cutscene
	var cutscene_mgr = get_node_or_null("/root/CutsceneManager")
	if cutscene_mgr and _ending_result.cutscene_id != "":
		cutscene_mgr.cutscene_ended.connect(_on_cutscene_ended, CONNECT_ONE_SHOT)
		cutscene_mgr.play_cutscene(_ending_result.cutscene_id)
	else:
		_show_ending_screen()


func _on_cutscene_ended(_id: String) -> void:
	_show_ending_screen()


## Shows the ending screen with type-specific content.
func _show_ending_screen() -> void:
	if ResourceLoader.exists(ENDING_SCREEN_PATH):
		var screen_scene := load(ENDING_SCREEN_PATH)
		if screen_scene:
			var screen = screen_scene.instantiate()
			if screen.has_method("setup"):
				screen.setup(_ending_result)
			get_tree().current_scene.add_child(screen)
			# Connect to screen's finished signal for credits transition
			if screen.has_signal("finished"):
				screen.finished.connect(_on_ending_screen_finished, CONNECT_ONE_SHOT)
			return

	# If no ending screen scene exists, go straight to credits
	_transition_to_credits()


func _on_ending_screen_finished() -> void:
	_transition_to_credits()


## Transitions to credits/summary display.
func _transition_to_credits() -> void:
	# Emit route_determined signal on StoryManager to mark story completion
	StoryManager.route_determined.emit()
	ending_complete.emit()
