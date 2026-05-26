class_name BossHealthBar
extends CanvasLayer
## Boss fight UI: displays boss name + health bar at top of screen.
## Call show_boss(name, max_hp, phases) to activate.
## Call update_health(current_hp) each frame.
## Call hide_boss() when fight ends.

signal boss_defeated

const BAR_WIDTH := 280.0
const BAR_HEIGHT := 8.0
const BAR_BORDER := 1.0
const BAR_Y := 20.0
const VIEWPORT_WIDTH := 320.0
const FILL_COLOR := Color("#D42A2A")
const EMPTY_COLOR := Color("#1A1A1A")
const BORDER_COLOR := Color("#0A0A0A")
const NOTCH_COLOR := Color.WHITE
const SLIDE_HIDDEN_Y := -20.0
const SLIDE_VISIBLE_Y := 8.0
const SLIDE_DURATION := 0.4
const LERP_SPEED := 4.0

var _max_hp := 1.0
var _current_hp := 1.0
var _display_hp := 1.0
var _phase_thresholds: Array[float] = []
var _active := false

var _container: Control
var _name_label: Label
var _bar_bg: ColorRect
var _bar_fill: ColorRect
var _notch_container: Control


func _ready() -> void:
	layer = 100
	add_to_group("boss_health_bar")
	_build_ui()
	_container.position.y = SLIDE_HIDDEN_Y
	_container.visible = false


func _process(delta: float) -> void:
	if not _active:
		return

	# Smooth lerp toward target HP
	_display_hp = lerpf(_display_hp, _current_hp, LERP_SPEED * delta)
	_update_bar_visual()


func show_boss(boss_name: String, max_hp: int, phases: int = 3) -> void:
	_max_hp = float(max_hp)
	_current_hp = _max_hp
	_display_hp = _max_hp
	_active = true

	_name_label.text = boss_name
	_bar_fill.size.x = BAR_WIDTH

	# Calculate phase thresholds (e.g. 3 phases -> notches at 66% and 33%)
	_phase_thresholds.clear()
	if phases > 1:
		for i in range(1, phases):
			_phase_thresholds.append(1.0 - (float(i) / float(phases)))

	_create_notches()

	_container.visible = true
	var tween := create_tween()
	tween.tween_property(_container, "position:y", SLIDE_VISIBLE_Y, SLIDE_DURATION)\
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func update_health(current_hp: int) -> void:
	_current_hp = clampf(float(current_hp), 0.0, _max_hp)
	if _current_hp <= 0.0 and _active:
		_active = false
		boss_defeated.emit()
		hide_boss()


func hide_boss() -> void:
	_active = false
	var tween := create_tween()
	tween.tween_property(_container, "position:y", SLIDE_HIDDEN_Y, SLIDE_DURATION)\
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tween.tween_callback(func(): _container.visible = false)


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "BossBarContainer"
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)

	# Boss name label
	_name_label = Label.new()
	_name_label.name = "BossName"
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name_label.position = Vector2(0.0, 0.0)
	_name_label.size = Vector2(VIEWPORT_WIDTH, 16.0)
	_name_label.add_theme_font_size_override("font_size", 10)
	_name_label.add_theme_color_override("font_color", Color.WHITE)
	_container.add_child(_name_label)

	# Bar background (border)
	var bar_x := (VIEWPORT_WIDTH - BAR_WIDTH) * 0.5 - BAR_BORDER
	_bar_bg = ColorRect.new()
	_bar_bg.name = "BarBorder"
	_bar_bg.color = BORDER_COLOR
	_bar_bg.position = Vector2(bar_x, BAR_Y - BAR_BORDER)
	_bar_bg.size = Vector2(BAR_WIDTH + BAR_BORDER * 2.0, BAR_HEIGHT + BAR_BORDER * 2.0)
	_container.add_child(_bar_bg)

	# Empty bar (dark gray background)
	var empty_bar := ColorRect.new()
	empty_bar.name = "BarEmpty"
	empty_bar.color = EMPTY_COLOR
	empty_bar.position = Vector2(bar_x + BAR_BORDER, BAR_Y)
	empty_bar.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	_container.add_child(empty_bar)

	# Fill bar (red HP)
	_bar_fill = ColorRect.new()
	_bar_fill.name = "BarFill"
	_bar_fill.color = FILL_COLOR
	_bar_fill.position = Vector2(bar_x + BAR_BORDER, BAR_Y)
	_bar_fill.size = Vector2(BAR_WIDTH, BAR_HEIGHT)
	_container.add_child(_bar_fill)

	# Container for phase notches
	_notch_container = Control.new()
	_notch_container.name = "Notches"
	_notch_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.add_child(_notch_container)


func _create_notches() -> void:
	# Clear existing notches
	for child in _notch_container.get_children():
		child.queue_free()

	var bar_x := (VIEWPORT_WIDTH - BAR_WIDTH) * 0.5

	for threshold in _phase_thresholds:
		var notch := ColorRect.new()
		notch.color = NOTCH_COLOR
		notch.size = Vector2(1.0, BAR_HEIGHT)
		notch.position = Vector2(bar_x + BAR_WIDTH * threshold, BAR_Y)
		_notch_container.add_child(notch)


func _update_bar_visual() -> void:
	var ratio := clampf(_display_hp / _max_hp, 0.0, 1.0)
	_bar_fill.size.x = BAR_WIDTH * ratio
