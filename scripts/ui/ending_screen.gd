# scripts/ui/ending_screen.gd
extends Control
## Controller for the narrative ending scenes.

@export var is_kill_path := true

@onready var title_label: Label = $VBoxContainer/TitleLabel
@onready var desc_label: Label = $VBoxContainer/DescLabel
@onready var menu_button: Button = $VBoxContainer/MenuButton

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if is_kill_path:
		title_label.text = "VICTORY — DEFEATED THE MAESTRO"
		desc_label.text = "You stood firm against the Doomsday Symphony. With a final crescendo, the Maestro fell, and the protection racket that held the dilapidated city was shattered forever. The streets are finally quiet."
	else:
		title_label.text = "HARMONY — BEFRIENDED THE MAESTRO"
		desc_label.text = "You listened to the music within the Maestro's madness. Reaching out in friendship, you forged an unbreakable bond. Together, you turned the doomsday cacophony into a beautiful symphony of peace."
	
	if not menu_button.pressed.is_connected(_on_menu_pressed):
		menu_button.pressed.connect(_on_menu_pressed)


func _on_menu_pressed() -> void:
	# Clear session state so next play starts clean
	GameManager.clear_session_state()
	# Transition back to main menu
	GameManager.change_scene("res://scenes/main_menu.tscn")
