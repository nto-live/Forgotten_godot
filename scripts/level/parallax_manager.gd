class_name ParallaxManager
extends ParallaxBackground
## Generates multi-layer parallax backgrounds for side-scrolling levels.
## Call setup(level_type) to create all layers procedurally.

enum LayerID { SKY, FAR, MID, NEAR, FOREGROUND }


func setup(level_type: LevelController.LevelType) -> void:
	# Try loading pre-made parallax images first
	var loaded := _try_load_parallax_images(level_type)
	if loaded:
		return
	
	# Fallback: generate procedurally
	var configs := _get_layer_configs()
	for layer_id in LayerID.values():
		var config: Dictionary = configs[layer_id]
		var img := _generate_layer_texture(level_type, layer_id, config.size)
		_add_layer(img, config)


func _try_load_parallax_images(level_type: LevelController.LevelType) -> bool:
	## Try to load pre-made parallax PNGs from Assets/Parallax/.
	var type_name := ""
	match level_type:
		LevelController.LevelType.STREET:
			type_name = "street"
		LevelController.LevelType.CATHEDRAL:
			type_name = "cathedral"
		LevelController.LevelType.SEWER:
			type_name = "sewer"
		_:
			type_name = "street"
	
	var far_path := "res://Assets/Parallax/parallax_%s_far.png" % type_name
	var mid_path := "res://Assets/Parallax/parallax_%s_mid.png" % type_name
	var near_path := "res://Assets/Parallax/parallax_%s_near.png" % type_name
	
	# Only use pre-made if all three layers exist
	if not ResourceLoader.exists(far_path):
		return false
	
	var configs := _get_layer_configs()
	
	# Sky layer (always procedural — simple gradient)
	var sky_config: Dictionary = configs[LayerID.SKY]
	var sky_img := _generate_sky(sky_config.size)
	_add_layer(sky_img, sky_config)
	
	# Far layer
	var far_tex := load(far_path) as Texture2D
	if far_tex:
		var far_config: Dictionary = configs[LayerID.FAR]
		_add_texture_layer(far_tex, far_config)
	
	# Mid layer
	if ResourceLoader.exists(mid_path):
		var mid_tex := load(mid_path) as Texture2D
		if mid_tex:
			var mid_config: Dictionary = configs[LayerID.MID]
			_add_texture_layer(mid_tex, mid_config)
	
	# Near layer
	if ResourceLoader.exists(near_path):
		var near_tex := load(near_path) as Texture2D
		if near_tex:
			var near_config: Dictionary = configs[LayerID.NEAR]
			_add_texture_layer(near_tex, near_config)
	
	return true


func _add_texture_layer(tex: Texture2D, config: Dictionary) -> void:
	var layer := ParallaxLayer.new()
	layer.motion_scale = config.motion_scale
	layer.motion_mirroring = Vector2(tex.get_width(), 0)
	add_child(layer)
	
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false
	sprite.position = Vector2(0, -240)
	sprite.z_index = config.z_index
	sprite.modulate = sprite.modulate * _get_threat_modulate()
	layer.add_child(sprite)


func _generate_sky(size: Vector2i) -> Image:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y in range(size.y):
		var t := float(y) / float(size.y)
		var color := Color(0.02 + t * 0.05, 0.02 + t * 0.03, 0.08 + t * 0.04)
		for x in range(size.x):
			img.set_pixel(x, y, color)
	return img


func _get_layer_configs() -> Dictionary:
	return {
		LayerID.SKY: {"motion_scale": Vector2(0.0, 0.0), "z_index": -100, "size": Vector2i(320, 240)},
		LayerID.FAR: {"motion_scale": Vector2(0.1, 0.0), "z_index": -80, "size": Vector2i(640, 240)},
		LayerID.MID: {"motion_scale": Vector2(0.3, 0.0), "z_index": -60, "size": Vector2i(640, 240)},
		LayerID.NEAR: {"motion_scale": Vector2(0.6, 0.0), "z_index": -40, "size": Vector2i(640, 240)},
		LayerID.FOREGROUND: {"motion_scale": Vector2(1.2, 0.0), "z_index": 20, "size": Vector2i(640, 240)},
	}


func _add_layer(img: Image, config: Dictionary) -> void:
	var layer := ParallaxLayer.new()
	layer.motion_scale = config.motion_scale
	layer.motion_mirroring = Vector2(config.size.x, 0)
	add_child(layer)

	var sprite := Sprite2D.new()
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.centered = false
	sprite.position = Vector2(0, -240)
	sprite.z_index = config.z_index
	sprite.modulate = sprite.modulate * _get_threat_modulate()
	layer.add_child(sprite)


func _get_threat_modulate() -> Color:
	var multiplier := Color(1.0, 1.0, 1.0)
	var bandit_inv = get_node_or_null("/root/BanditInvasion")
	if bandit_inv and bandit_inv.has_method("get_average_threat"):
		var avg_threat: float = bandit_inv.get_average_threat()
		# Scale dynamically to reddish/orange tint as threat goes up (0.0 to 5.0)
		var factor := avg_threat / 5.0
		# Lerp from standard white to a dramatically hostile reddish-apocalyptic orange
		multiplier = Color(1.0, 1.0, 1.0).lerp(Color(1.2, 0.45, 0.3), factor)
	return multiplier


func _generate_layer_texture(level_type: LevelController.LevelType, layer_id: int, size: Vector2i) -> Image:
	match level_type:
		LevelController.LevelType.STREET:
			return _generate_street_layer(layer_id, size)
		LevelController.LevelType.CATHEDRAL:
			return _generate_cathedral_layer(layer_id, size)
		LevelController.LevelType.SEWER:
			return _generate_sewer_layer(layer_id, size)
		_:
			return _generate_street_layer(layer_id, size)


# ---------------------------------------------------------------------------
# Street Level Textures
# ---------------------------------------------------------------------------

func _generate_street_layer(layer_id: int, size: Vector2i) -> Image:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	match layer_id:
		LayerID.SKY:
			_fill_gradient(img, Color("2A1A3A"), Color("5A2A1A"))
		LayerID.FAR:
			_draw_street_far(img)
		LayerID.MID:
			_draw_street_mid(img)
		LayerID.NEAR:
			_draw_street_near(img)
		LayerID.FOREGROUND:
			_draw_street_foreground(img)

	return img


func _draw_street_far(img: Image) -> void:
	var building_color := Color("0A0A2A")
	var w := img.get_width()
	var h := img.get_height()
	var x := 0
	while x < w:
		var bw := randi_range(30, 60)
		var bh := randi_range(80, 180)
		_fill_rect(img, x, h - bh, bw, bh, building_color)
		x += bw + randi_range(5, 20)


func _draw_street_mid(img: Image) -> void:
	var wall_color := Color("6B3A3A")
	var window_color := Color("C8A832")
	var w := img.get_width()
	var h := img.get_height()
	var x := 0
	while x < w:
		var bw := randi_range(40, 80)
		var bh := randi_range(100, 200)
		var by := h - bh
		_fill_rect(img, x, by, bw, bh, wall_color)
		# Windows
		for wy in range(by + 10, h - 16, 20):
			for wx in range(x + 6, x + bw - 6, 14):
				_fill_rect(img, wx, wy, 4, 4, window_color)
		x += bw + randi_range(2, 10)


func _draw_street_near(img: Image) -> void:
	var brick_color := Color("8B3A3A")
	var neon_color := Color("D42A2A")
	var dark := Color("1A1A1A")
	var w := img.get_width()
	var h := img.get_height()
	var x := 0
	while x < w:
		var bw := randi_range(50, 100)
		var bh := randi_range(120, 220)
		var by := h - bh
		_fill_rect(img, x, by, bw, bh, brick_color)
		# Neon sign
		if randf() > 0.4:
			var sx := x + randi_range(8, bw - 24)
			var sy := by + randi_range(10, 30)
			_fill_rect(img, sx, sy, 16, 6, neon_color)
		# Fire escape lines
		for fy in range(by + 30, h - 20, 28):
			_fill_rect(img, x + 2, fy, 3, 20, dark)
			_fill_rect(img, x + 2, fy, 12, 2, dark)
		x += bw + randi_range(3, 12)


func _draw_street_foreground(img: Image) -> void:
	var lamp_color := Color("2A2A2A")
	var light_color := Color("C8A832")
	var fence_color := Color("3A3A3A")
	var w := img.get_width()
	var h := img.get_height()
	# Street lamps
	for lx in range(40, w, 120):
		_fill_rect(img, lx, h - 80, 2, 70, lamp_color)
		_fill_rect(img, lx - 2, h - 82, 6, 4, lamp_color)
		_fill_rect(img, lx - 1, h - 86, 4, 4, light_color)
	# Chain-link fence at bottom
	for fx in range(0, w, 4):
		_fill_rect(img, fx, h - 20, 1, 20, fence_color)
	for fy in range(h - 20, h, 6):
		_fill_rect(img, 0, fy, w, 1, fence_color)


# ---------------------------------------------------------------------------
# Cathedral Level Textures
# ---------------------------------------------------------------------------

func _generate_cathedral_layer(layer_id: int, size: Vector2i) -> Image:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	match layer_id:
		LayerID.SKY:
			_fill_gradient(img, Color("1A1A4A"), Color("3A1A5A"))
		LayerID.FAR:
			_draw_cathedral_far(img)
		LayerID.MID:
			_draw_cathedral_mid(img)
		LayerID.NEAR:
			_draw_cathedral_near(img)
		LayerID.FOREGROUND:
			_draw_cathedral_foreground(img)

	return img


func _draw_cathedral_far(img: Image) -> void:
	var stone := Color("1A1A2A")
	var w := img.get_width()
	var h := img.get_height()
	# Gothic arches
	for ax in range(40, w, 100):
		var arch_h := randi_range(120, 200)
		var arch_w := randi_range(30, 50)
		var by := h - arch_h
		# Pillars
		_fill_rect(img, ax, by + 20, 6, arch_h - 20, stone)
		_fill_rect(img, ax + arch_w - 6, by + 20, 6, arch_h - 20, stone)
		# Arch top (pointed)
		var cx := ax + arch_w / 2
		for py in range(0, 20):
			var half_w: int = int((1.0 - float(py) / 20.0) * arch_w * 0.5)
			_fill_rect(img, cx - half_w, by + py, half_w * 2, 1, stone)


func _draw_cathedral_mid(img: Image) -> void:
	var pillar_color := Color("4A4A5A")
	var gold := Color("C8A832")
	var w := img.get_width()
	var h := img.get_height()
	# Stone pillars
	for px in range(30, w, 80):
		_fill_rect(img, px, h - 200, 12, 200, pillar_color)
		# Capital at top
		_fill_rect(img, px - 3, h - 204, 18, 6, pillar_color)
	# Chandeliers
	for cx in range(70, w, 160):
		var cy := h - 180
		_fill_rect(img, cx, cy, 2, 12, pillar_color)
		for i in range(-6, 8, 4):
			img.set_pixel(cx + i, cy + 12, gold)
			img.set_pixel(cx + i, cy + 14, gold)


func _draw_cathedral_near(img: Image) -> void:
	var wall_color := Color("3A5A5A")
	var pattern_color := Color("2A4A4A")
	var w := img.get_width()
	var h := img.get_height()
	# Teal stone walls
	_fill_rect(img, 0, h - 160, w, 160, wall_color)
	# Carved patterns (diamond shapes)
	for px in range(20, w, 40):
		for py in range(h - 150, h - 20, 40):
			for d in range(0, 6):
				var left := px + 6 - d
				var right := px + 6 + d
				if left >= 0 and left < w and (py + d) < h:
					img.set_pixel(left, py + d, pattern_color)
				if right >= 0 and right < w and (py + d) < h:
					img.set_pixel(right, py + d, pattern_color)
				if left >= 0 and left < w and (py + 12 - d) < h:
					img.set_pixel(left, py + 12 - d, pattern_color)
				if right >= 0 and right < w and (py + 12 - d) < h:
					img.set_pixel(right, py + 12 - d, pattern_color)


func _draw_cathedral_foreground(img: Image) -> void:
	var candle_color := Color("C86A2A")
	var w := img.get_width()
	var h := img.get_height()
	# Candle flames scattered
	for cx in range(20, w, 50):
		var cy := h - randi_range(30, 60)
		img.set_pixel(cx, cy, candle_color)
		img.set_pixel(cx, cy - 1, candle_color)
		img.set_pixel(cx - 1, cy, candle_color)
		img.set_pixel(cx + 1, cy, candle_color)
		if cy - 2 >= 0:
			img.set_pixel(cx, cy - 2, Color("FFA040"))


# ---------------------------------------------------------------------------
# Sewer Level Textures
# ---------------------------------------------------------------------------

func _generate_sewer_layer(layer_id: int, size: Vector2i) -> Image:
	var img := Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	match layer_id:
		LayerID.SKY:
			img.fill(Color("000000"))
		LayerID.FAR:
			_draw_sewer_far(img)
		LayerID.MID:
			_draw_sewer_mid(img)
		LayerID.NEAR:
			_draw_sewer_near(img)
		LayerID.FOREGROUND:
			_draw_sewer_foreground(img)

	return img


func _draw_sewer_far(img: Image) -> void:
	var glow_color := Color("1A3A1A")
	var w := img.get_width()
	var h := img.get_height()
	img.fill(Color("000000"))
	# Faint green glow circles
	for cx in range(60, w, 120):
		var cy := randi_range(80, h - 80)
		for r in range(8, 20):
			_draw_circle_outline(img, cx, cy, r, glow_color)


func _draw_sewer_mid(img: Image) -> void:
	var rust := Color("5A3A1A")
	var metal := Color("2A2A3A")
	var w := img.get_width()
	var h := img.get_height()
	# Horizontal pipes
	for py in range(40, h - 40, 50):
		_fill_rect(img, 0, py, w, 8, metal)
		_fill_rect(img, 0, py + 1, w, 6, rust)
		# Junction circles
		for jx in range(60, w, 100):
			_draw_circle_outline(img, jx, py + 4, 6, metal)


func _draw_sewer_near(img: Image) -> void:
	var brick := Color("3A2A1A")
	var slime := Color("3A5A1A")
	var w := img.get_width()
	var h := img.get_height()
	# Dark brick wall
	_fill_rect(img, 0, h - 180, w, 180, brick)
	# Brick pattern
	for by in range(h - 180, h, 12):
		var offset: int = 0 if (by / 12) % 2 == 0 else 10
		for bx in range(offset, w, 20):
			_fill_rect(img, bx, by, 18, 10, brick.lightened(0.05))
			_fill_rect(img, bx, by + 10, 18, 2, brick.darkened(0.1))
	# Slime streaks
	for sx in range(30, w, 70):
		var sy := h - 180
		var streak_len := randi_range(20, 60)
		for i in range(streak_len):
			var px := sx + randi_range(-1, 1)
			if px >= 0 and px < w and (sy + i) < h:
				img.set_pixel(px, sy + i, slime)


func _draw_sewer_foreground(img: Image) -> void:
	var drop_color := Color("4A6A8A")
	var w := img.get_width()
	var h := img.get_height()
	# Water drops
	for dx in range(15, w, 40):
		var dy := randi_range(40, h - 40)
		img.set_pixel(dx, dy, drop_color)
		img.set_pixel(dx, dy + 1, drop_color)
		img.set_pixel(dx - 1, dy + 1, drop_color)
		img.set_pixel(dx + 1, dy + 1, drop_color)
		img.set_pixel(dx, dy + 2, drop_color)


# ---------------------------------------------------------------------------
# Drawing Helpers
# ---------------------------------------------------------------------------

func _fill_gradient(img: Image, top_color: Color, bottom_color: Color) -> void:
	var h := img.get_height()
	var w := img.get_width()
	for y in h:
		var t := float(y) / float(h - 1)
		var color := top_color.lerp(bottom_color, t)
		for x in w:
			img.set_pixel(x, y, color)


func _fill_rect(img: Image, x: int, y: int, w: int, h: int, color: Color) -> void:
	var img_w := img.get_width()
	var img_h := img.get_height()
	for py in range(maxi(y, 0), mini(y + h, img_h)):
		for px in range(maxi(x, 0), mini(x + w, img_w)):
			img.set_pixel(px, py, color)


func _draw_circle_outline(img: Image, cx: int, cy: int, radius: int, color: Color) -> void:
	var img_w := img.get_width()
	var img_h := img.get_height()
	# Simple midpoint circle
	var x := radius
	var y := 0
	var err := 1 - radius
	while x >= y:
		_set_pixel_safe(img, cx + x, cy + y, color, img_w, img_h)
		_set_pixel_safe(img, cx - x, cy + y, color, img_w, img_h)
		_set_pixel_safe(img, cx + x, cy - y, color, img_w, img_h)
		_set_pixel_safe(img, cx - x, cy - y, color, img_w, img_h)
		_set_pixel_safe(img, cx + y, cy + x, color, img_w, img_h)
		_set_pixel_safe(img, cx - y, cy + x, color, img_w, img_h)
		_set_pixel_safe(img, cx + y, cy - x, color, img_w, img_h)
		_set_pixel_safe(img, cx - y, cy - x, color, img_w, img_h)
		y += 1
		if err < 0:
			err += 2 * y + 1
		else:
			x -= 1
			err += 2 * (y - x) + 1


func _set_pixel_safe(img: Image, x: int, y: int, color: Color, w: int, h: int) -> void:
	if x >= 0 and x < w and y >= 0 and y < h:
		img.set_pixel(x, y, color)
