class_name BackDashEffect
extends Node2D
## Visual afterimage effect for the back dash ability.
## Creates a fading ghost sprite at the player's position.

var fade_duration := 0.3


func _ready() -> void:
	_create_afterimage()
	# Auto-cleanup
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, fade_duration)
	tween.tween_callback(queue_free)


func _create_afterimage() -> void:
	var sprite := Sprite2D.new()
	var img := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.5, 0.7, 1.0, 0.5))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	add_child(sprite)
