extends Area2D
class_name OverworldAbility
## A collectible ability scattered on the overworld map that triggers a celebration on collection.

signal collected(ability_id: String)

var ability_id: String = ""
var ability_name: String = ""
var discipline: String = ""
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
	
	# Create a beautiful glowing retro magical star/orb texture (14x14)
	var img := Image.create(14, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(14):
		for y in range(14):
			var dx := absf(x - 6.5)
			var dy := absf(y - 6.5)
			if dx + dy <= 6.0:
				# Outer glow/ring
				if dx + dy > 4.0:
					img.set_pixel(x, y, color.darkened(0.2))
				# Sparkling diamond core
				elif dx <= 1.0 or dy <= 1.0:
					img.set_pixel(x, y, Color.WHITE)
				else:
					img.set_pixel(x, y, color)
	
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	add_child(sprite)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 12.0
	col_shape.shape = shape
	add_child(col_shape)
	
	# Star halo text above
	var label := Label.new()
	label.text = "★"
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 9)
	label.position = Vector2(-2, -15)
	label.z_index = 10
	add_child(label)
	
	# Gentle hover & spin animation (visual excellence)
	var tween := create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -4.0, 0.6).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	
	var rot_tween := create_tween().set_loops()
	rot_tween.tween_property(sprite, "rotation", TAU, 2.0)


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerOverworld:
		# Also accept if player is inside a vehicle and vehicle overlaps
		if not body.is_in_group("player"):
			return

	var stats := GameManager.player_stats
	if not stats:
		return

	# Add to collected abilities
	stats.add_ability(ability_id)

	# Apply stat effect if applicable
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
	
	# Play sound
	AudioManager.play_sfx("levelup")
	
	# Trigger large triumphant pop-up celebration
	var celebration = get_node_or_null("/root/AbilityCelebration")
	if celebration and celebration.has_method("celebrate"):
		var subtitle := "[%s] %s" % [discipline, effect_desc] if effect_desc != "" else "[%s] Passive Unlocked!" % discipline
		celebration.celebrate(ability_name, subtitle)
	
	# Show floating confirmation label locally
	_show_floating_label(global_position, "%s Collected!" % ability_name)
	
	# Emit signal and queue free
	collected.emit(ability_id)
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
	
	var root := get_tree().current_scene
	if root:
		root.add_child(label)
		
		var tween := root.create_tween()
		tween.tween_property(label, "position:y", label.position.y - 30, 0.6)
		tween.parallel().tween_interval(2.5)
		tween.tween_property(label, "modulate:a", 0.0, 0.6)
		tween.tween_callback(label.queue_free)
