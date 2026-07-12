extends Area2D
class_name OverworldWeapon
## A collectible weapon scattered on the overworld map that equips Charlie with new combat stats.

signal collected(weapon_id: String)

var weapon_id: String = ""
var weapon_name: String = ""
var color: Color = Color.WHITE

func _ready() -> void:
	collision_layer = 0
	collision_mask = 1 # Detect player (layer 1)
	body_entered.connect(_on_body_entered)
	
	var is_ability := weapon_id.begins_with("proc_ability_")
	if is_ability:
		var ability_id = weapon_id.substr("proc_ability_".length())
		var ab = null
		var ability_mgr = get_node_or_null("/root/AbilityManager")
		if ability_mgr:
			ab = ability_mgr.get_ability(ability_id)
		if ab:
			weapon_name = ab.ability_name
		else:
			weapon_name = "Voice Ability"
		color = Color(0.9, 0.2, 0.8) # Pink/Purple for voice abilities
	else:
		# Fetch weapon details to configure name and color from the registry
		var w = WeaponRegistry.get_weapon(weapon_id)
		if w:
			weapon_name = w.weapon_name
			color = w.color
	
	# Visual representation (diamond star colored by weapon theme)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	
	var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(12):
		for y in range(12):
			var dx := absf(x - 5.5)
			var dy := absf(y - 5.5)
			if dx + dy <= 5.0:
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
	shape.radius = 12.0
	col_shape.shape = shape
	add_child(col_shape)
	
	# Small indicator label above it (like a sword/cross ⚔ or music note ♫)
	var label := Label.new()
	label.text = "♫" if is_ability else "⚔"
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-3, -14)
	label.z_index = 10
	add_child(label)
	
	# Gentle float animation
	var tween := create_tween().set_loops()
	tween.tween_property(sprite, "position:y", -3.0, 0.8).set_trans(Tween.TRANS_SINE)
	tween.tween_property(sprite, "position:y", 0.0, 0.8).set_trans(Tween.TRANS_SINE)


func _on_body_entered(body: Node2D) -> void:
	if not body is PlayerOverworld:
		if not body.is_in_group("player"):
			return

	var stats := GameManager.player_stats
	if not stats:
		return

	var is_ability := weapon_id.begins_with("proc_ability_")
	if is_ability:
		var ability_id = weapon_id.substr("proc_ability_".length())
		var ability_mgr = get_node_or_null("/root/AbilityManager")
		if ability_mgr:
			if not ability_mgr.is_unlocked(ability_id):
				ability_mgr.unlocked_abilities.append(ability_id)
				ability_mgr.upgrade_levels[ability_id] = 1
				ability_mgr.ability_unlocked.emit(ability_id)
			
			var equipped := false
			for slot in range(4):
				if ability_mgr.equipped_slots[slot] == "":
					ability_mgr.equip_ability(ability_id, slot)
					equipped = true
					break
			if not equipped:
				ability_mgr.equip_ability(ability_id, 2)
				
		# Play sound
		AudioManager.play_sfx("levelup")
		# Show floating label
		_show_floating_label(global_position, "UNLOCKED VOICE: %s" % weapon_name)
	else:
		# Equip the weapon
		stats.equipped_weapon = weapon_id
		
		# Get stats description
		var w = WeaponRegistry.get_weapon(weapon_id)
		var desc = "%s (DMG:%d KB:%.0f)" % [w.weapon_name, w.damage, w.knockback_force]
		
		# Play sound
		AudioManager.play_sfx("coin")
		
		# Show floating label
		_show_floating_label(global_position, "EQUIPPED: %s" % desc)
	
	# Emit signal and queue free
	collected.emit(weapon_id)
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
	label.global_position = pos + Vector2(-80, -24)
	
	var root := get_tree().current_scene
	if root:
		root.add_child(label)
		
		var tween := root.create_tween()
		tween.tween_property(label, "position:y", label.position.y - 30, 0.6)
		tween.parallel().tween_interval(2.5)
		tween.tween_property(label, "modulate:a", 0.0, 0.6)
		tween.tween_callback(label.queue_free)
