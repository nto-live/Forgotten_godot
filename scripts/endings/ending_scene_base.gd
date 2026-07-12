class_name EndingSceneBase
extends Node2D
## Base class for ending scenes. Shows ending text, waits, then returns to menu.

signal finished

@export var background_color: Color = Color(0.1, 0.1, 0.1)
@export var display_duration: float = 8.0

var _label: Label
var _bg: ColorRect
var _timer: Timer


func _ready() -> void:
	_build_scene()
	_start_timer()


func setup(result: EndingResult) -> void:
	if _label and result:
		_label.text = result.credits_text


func _build_scene() -> void:
	# Background
	_bg = ColorRect.new()
	_bg.color = background_color
	_bg.size = Vector2(320, 240)
	_bg.position = Vector2.ZERO
	add_child(_bg)

	# Credits label
	_label = Label.new()
	_label.text = "The End."
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.size = Vector2(280, 200)
	_label.position = Vector2(20, 20)
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", Color.WHITE)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(_label)


func _start_timer() -> void:
	_timer = Timer.new()
	_timer.wait_time = display_duration
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	_timer.start()


func _on_timer_timeout() -> void:
	finished.emit()
	# Return to main menu
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
