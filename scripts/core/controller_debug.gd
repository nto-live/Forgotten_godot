extends Node
## Debug script to diagnose controller/gamepad connectivity.
## Autoload: ControllerDebug
## Logs joypad connections, disconnections, and all joypad input events.
## Displays an on-screen indicator showing controller status.
## Remove this autoload once the controller issue is resolved.

var _label: Label = null
var _canvas: CanvasLayer = null
var _last_input_time := 0.0
var _last_button := -1
var _connected_count := 0
var _controller_name := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Connect to the joy_connection_changed signal
	Input.joy_connection_changed.connect(_on_joy_connection_changed)
	
	# Print all currently connected joypads at startup
	var joypads := Input.get_connected_joypads()
	_connected_count = joypads.size()
	if joypads.is_empty():
		print("[ControllerDebug] ⚠ NO JOYPADS DETECTED at startup!")
		print("[ControllerDebug] Make sure your controller is plugged in BEFORE launching the game.")
	else:
		print("[ControllerDebug] ✓ Found %d joypad(s) at startup:" % joypads.size())
		for device_id in joypads:
			var joy_name := Input.get_joy_name(device_id)
			var guid := Input.get_joy_guid(device_id)
			_controller_name = joy_name
			print("[ControllerDebug]   Device %d: '%s' (GUID: %s)" % [device_id, joy_name, guid])
			# Check if the controller is recognized in the SDL gamepad database
			var is_known := Input.is_joy_known(device_id)
			print("[ControllerDebug]   Known in gamepad DB: %s" % str(is_known))
			if not is_known:
				print("[ControllerDebug]   ⚠ Controller NOT in gamepad DB — buttons may not map correctly!")
				print("[ControllerDebug]   Try adding a custom mapping via Input.add_joy_mapping()")
	
	# Create on-screen debug overlay
	_create_overlay()


func _create_overlay() -> void:
	_canvas = CanvasLayer.new()
	_canvas.layer = 100
	add_child(_canvas)
	
	_label = Label.new()
	_label.position = Vector2(4, 4)
	_label.add_theme_font_size_override("font_size", 8)
	_label.z_index = 100
	_canvas.add_child(_label)
	_update_overlay()


func _update_overlay() -> void:
	if not _label:
		return
	
	var joypads := Input.get_connected_joypads()
	if joypads.is_empty():
		_label.text = "🎮 NO CONTROLLER DETECTED"
		_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	else:
		var status := "🎮 %s (x%d)" % [_controller_name, joypads.size()]
		if _last_button >= 0:
			status += " | Last: btn %d" % _last_button
		_label.text = status
		_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))


func _on_joy_connection_changed(device_id: int, connected: bool) -> void:
	if connected:
		var joy_name := Input.get_joy_name(device_id)
		var guid := Input.get_joy_guid(device_id)
		_controller_name = joy_name
		_connected_count += 1
		print("[ControllerDebug] ✓ Joypad CONNECTED: Device %d = '%s' (GUID: %s)" % [device_id, joy_name, guid])
		print("[ControllerDebug]   Known in gamepad DB: %s" % str(Input.is_joy_known(device_id)))
	else:
		_connected_count -= 1
		print("[ControllerDebug] ✗ Joypad DISCONNECTED: Device %d" % device_id)
	_update_overlay()


func _input(event: InputEvent) -> void:
	# Log ALL joypad events to verify input is reaching Godot
	if event is InputEventJoypadButton:
		var btn_event := event as InputEventJoypadButton
		var state := "PRESSED" if btn_event.pressed else "released"
		_last_button = btn_event.button_index
		_last_input_time = Time.get_ticks_msec() / 1000.0
		print("[ControllerDebug] JoypadButton: device=%d button=%d %s" % [
			btn_event.device, btn_event.button_index, state
		])
		_update_overlay()
	elif event is InputEventJoypadMotion:
		var motion_event := event as InputEventJoypadMotion
		# Only log significant axis movement to avoid spam
		if abs(motion_event.axis_value) > 0.3:
			_last_input_time = Time.get_ticks_msec() / 1000.0
			print("[ControllerDebug] JoypadMotion: device=%d axis=%d value=%.2f" % [
				motion_event.device, motion_event.axis, motion_event.axis_value
			])
