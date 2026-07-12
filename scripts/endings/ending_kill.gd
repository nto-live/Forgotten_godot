extends EndingSceneBase
## Kill ending — dark red theme.


func _ready() -> void:
	background_color = Color(0.3, 0.05, 0.05)
	super._ready()
	_label.text = "The Dark Path — Violence consumed everything in its path."
