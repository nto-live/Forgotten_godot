extends EndingSceneBase
## Generic ending screen used by EndingPresenter.
## Adapts its appearance based on the EndingResult passed to setup().

var _setup_called := false


func _ready() -> void:
	# Don't call super._ready() yet — wait for setup() to configure colors.
	# Safety fallback: if setup() isn't called within 1 second, build with defaults.
	await get_tree().create_timer(1.0).timeout
	if not _setup_called:
		background_color = Color(0.15, 0.15, 0.18)
		_build_scene()
		_start_timer()
		_label.text = "The End."


func setup(result: EndingResult) -> void:
	_setup_called = true

	# Configure appearance based on ending variant
	match result.variant:
		"kill":
			background_color = Color(0.3, 0.05, 0.05)
		"befriend":
			background_color = Color(0.35, 0.25, 0.05)
		_:
			background_color = Color(0.15, 0.15, 0.18)

	# Now build the scene with the correct colors
	_build_scene()
	_start_timer()

	# Set the credits text from the result
	if _label and result.credits_text != "":
		_label.text = result.credits_text
