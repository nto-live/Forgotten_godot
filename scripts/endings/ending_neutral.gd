extends EndingSceneBase
## Neutral ending — grey muted theme.


func _ready() -> void:
	background_color = Color(0.15, 0.15, 0.18)
	super._ready()
	_label.text = "The Lonely Path — Neither world claimed you as its own."
