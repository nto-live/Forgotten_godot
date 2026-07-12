extends CanvasLayer
## HUD indicator showing active speed boost duration.
## Displays a small progress bar in the bottom-left corner that depletes over time.

var _bar: ProgressBar
var _container: Control
var _total_duration: float = 0.0


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_container.visible = false


func _process(_delta: float) -> void:
	var speed_ctrl = _get_speed_controller()
	if not speed_ctrl:
		_container.visible = false
		return

	if speed_ctrl.is_pickup_active():
		_container.visible = true
		var remaining = speed_ctrl.get_pickup_time_remaining()
		# Track total duration on first frame of activation
		if _total_duration <= 0.0 or remaining > _total_duration:
			_total_duration = remaining
		if _total_duration > 0.0:
			_bar.value = remaining / _total_duration
		else:
			_bar.value = 0.0
	else:
		_container.visible = false
		_total_duration = 0.0


func _get_speed_controller():
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player: Node = players[0]
		var ctrl = player.get_node_or_null("SpeedController")
		return ctrl
	return null


func _build_ui() -> void:
	_container = Control.new()
	_container.name = "SpeedBoostContainer"
	# Position at bottom-left corner
	_container.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_container.position = Vector2(8, -16)
	_container.size = Vector2(60, 8)
	add_child(_container)

	# Progress bar
	_bar = ProgressBar.new()
	_bar.position = Vector2.ZERO
	_bar.size = Vector2(60, 8)
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.value = 1.0
	_bar.show_percentage = false

	# Style: blue/cyan colored bar
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color(0.2, 0.7, 0.9)
	fill_style.set_corner_radius_all(0)
	_bar.add_theme_stylebox_override("fill", fill_style)

	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.1, 0.1, 0.15, 0.8)
	bg_style.border_color = Color(0.3, 0.5, 0.6)
	bg_style.set_border_width_all(1)
	bg_style.set_corner_radius_all(0)
	_bar.add_theme_stylebox_override("background", bg_style)

	_container.add_child(_bar)
