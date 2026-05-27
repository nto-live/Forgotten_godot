extends Area2D
class_name OverworldItem
## A collectible item scattered on the overworld map that grants a unique stat effect.

signal collected(item_id: String)

var item_id: String = ""
var item_name: String = ""
var item_description: String = ""
var effect_type: String = "" # MAX_LIFE, HEAL, MAX_AMMO, AMMO, CASH, XP, TICKETS
var effect_value: int = 0
var color: Color = Color.WHITE

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 # Detect player (layer 1)
	body_entered.connect(_on_body_entered)
	
	# Programmatic visual representation
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	
	# Create a beautiful glowing star/diamond texture
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(12):
		for y in range(12):
			var dx := absf(x - 5.5)
			var dy := absf(y - 5.5)
			if dx + dy <= 5.0:
				# Outer glow
				if dx + dy > 3.0:
					img.set_pixel(x, y, color.darkened(0.2))
				else:
					img.set_pixel(x, y, color)
	
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	add_child(sprite)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 10.0
	col_shape.shape = shape
	add_child(col_shape)
	
	# Small indicator label above it (like an asterisk ✦)
	var label := Label.new()
	label.text = "✦"
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-2, -14)
	label.z_index = 10
	add_child(label)
	
	# Simple animation (gentle floating)
	var tween := create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -3.0, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", 0.0, 0.8).set_trans(Tween.TRANS_SINE)


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerOverworld:
		# Also accept if player is inside a vehicle and vehicle overlaps
		if not body.is_in_group("player"):
			return

	var stats := GameManager.player_stats
	if not stats:
		return

	# Apply stat effect
	var effect_desc := ""
	match effect_type:
		"MAX_LIFE":
			stats.increase_max_life(effect_value)
			effect_desc = "+%d Max Life" % effect_value
		"HEAL":
			stats.heal(effect_value)
			effect_desc = "+%d Health" % effect_value
		"MAX_AMMO":
			stats.increase_max_ammo(effect_value)
			effect_desc = "+%d Max Ammo" % effect_value
		"AMMO":
			stats.restore_ammo(effect_value)
			effect_desc = "+%d Ammo" % effect_value
		"CASH":
			stats.add_cash(effect_value)
			effect_desc = "+$%d Cash" % effect_value
		"XP":
			stats.add_xp(effect_value)
			effect_desc = "+%d XP" % effect_value
		"TICKETS":
			stats.add_ticket_stubs(effect_value)
			effect_desc = "+%d Tickets" % effect_value
		"DEFENSE":
			stats.add_item(item_id)
			effect_desc = "Equipped"
	
	# Play sound
	AudioManager.play_sfx("coin")
	
	# Show floating confirmation text
	_show_floating_label(global_position, "%s: %s" % [item_name, effect_desc])
	
	# Emit signal and queue free
	collected.emit(item_id)
	queue_free()


func _show_floating_label(pos: Vector2, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.z_index = 100
	label.global_position = pos + Vector2(-60, -24)
	
	# Add to scene root so it doesn't get freed with the item
	var root := get_tree().current_scene
	if root:
		root.add_child(label)
		
		var tween := root.create_tween()
		tween.tween_property(label, "position:y", label.position.y - 30, 0.6)
		tween.parallel().tween_interval(2.5)
		tween.tween_property(label, "modulate:a", 0.0, 0.6)
		tween.tween_callback(label.queue_free)
