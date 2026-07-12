class_name UpThrustEffect
extends SingingAttackEffect
## Upward singing attack effect — hitbox above player, upward sound wave visual.

func _ready() -> void:
	effect_duration = 0.2
	knockback_force = 80.0
	super._ready()
	_setup_hitbox()


func _setup_hitbox() -> void:
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16.0, 32.0)
	col.shape = shape
	col.position = Vector2(0, -16.0)  # Above the effect origin
	add_child(col)


func _create_default_visual() -> void:
	## Upward sound wave visual — expanding arc above player.
	var sprite := Sprite2D.new()
	var w := 16
	var h := 32
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	# Draw upward wave pattern
	for y in range(h):
		var alpha := 1.0 - (float(y) / float(h))
		var width_at_y := int(w * (1.0 - float(y) / float(h) * 0.5))
		var start_x := (w - width_at_y) / 2
		for x in range(start_x, start_x + width_at_y):
			img.set_pixel(x, y, Color(0.7, 0.9, 1.0, alpha * 0.8))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 10
	sprite.position = Vector2(0, -16.0)
	add_child(sprite)
	_visual_instance = sprite
	# Animate upward and fade
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(sprite, "position:y", sprite.position.y - 8.0, effect_duration)
	tween.tween_property(sprite, "modulate:a", 0.0, effect_duration)
