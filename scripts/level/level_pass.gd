class_name LevelPassGenerator
extends Node2D
## Generates a short pass-type traversal level (no combat waves).
## On reaching the exit, reads pass_destination from GameManager metadata
## and transitions the player to the appropriate screen or region.

const TILE_SIZE := 16
const LEVEL_WIDTH := 20  # 20 tiles wide (320px) — short traversal

var platform_positions: Array[Vector2] = []


func _ready() -> void:
	randomize()
	generate()


func generate() -> void:
	_create_ground()
	_create_platforms()
	_create_boundaries()
	_create_exit()


func _create_ground() -> void:
	var ground := StaticBody2D.new()
	ground.name = "Ground"
	add_child(ground)
	ground.position = Vector2(LEVEL_WIDTH * TILE_SIZE * 0.5, TILE_SIZE * 0.5)

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(LEVEL_WIDTH * TILE_SIZE, TILE_SIZE)
	col.shape = shape
	ground.add_child(col)

	# Visual — load street ground texture or fallback
	var ground_tex_path := "res://Assets/Tiles/tile_ground_street.png"
	var ground_tex: Texture2D = null
	if ResourceLoader.exists(ground_tex_path):
		ground_tex = load(ground_tex_path) as Texture2D

	if ground_tex:
		var tile_w := ground_tex.get_width()
		var x := -LEVEL_WIDTH * TILE_SIZE * 0.5
		while x < LEVEL_WIDTH * TILE_SIZE * 0.5:
			var s := Sprite2D.new()
			s.texture = ground_tex
			s.centered = false
			s.position = Vector2(x, -TILE_SIZE * 0.5)
			ground.add_child(s)
			x += tile_w
	else:
		var sprite := Sprite2D.new()
		var img := Image.create(LEVEL_WIDTH * TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.3, 0.3, 0.35))
		sprite.texture = ImageTexture.create_from_image(img)
		ground.add_child(sprite)

	ground.collision_layer = 4
	platform_positions.append(Vector2(LEVEL_WIDTH * TILE_SIZE * 0.5, 0.0))


func _create_platforms() -> void:
	# Only 2-3 simple platforms for a short traversal section
	var platform_count := randi_range(2, 3)
	var heights := [40.0, 64.0, 48.0]

	for i in platform_count:
		var plat_width := randf_range(48.0, 96.0)
		var x := randf_range(48.0, (LEVEL_WIDTH - 4) * TILE_SIZE)
		var y: float = -heights[i % heights.size()]

		var platform := StaticBody2D.new()
		platform.name = "Platform_%d" % i
		add_child(platform)
		platform.position = Vector2(x, y)

		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(plat_width, 8.0)
		col.shape = shape
		col.one_way_collision = true
		platform.add_child(col)

		# Visual fallback
		var sprite := Sprite2D.new()
		var plat_tex_path := "res://Assets/Tiles/tile_platform.png"
		if ResourceLoader.exists(plat_tex_path):
			var plat_tex := load(plat_tex_path) as Texture2D
			var pt_w := plat_tex.get_width()
			var px := -plat_width * 0.5
			while px < plat_width * 0.5:
				var s := Sprite2D.new()
				s.texture = plat_tex
				s.centered = false
				s.position = Vector2(px, -4)
				platform.add_child(s)
				px += pt_w
		else:
			var img := Image.create(int(plat_width), 8, false, Image.FORMAT_RGBA8)
			img.fill(Color(0.4, 0.4, 0.45))
			sprite.texture = ImageTexture.create_from_image(img)
			platform.add_child(sprite)

		platform.collision_layer = 4
		platform_positions.append(Vector2(x, y))


func _create_boundaries() -> void:
	var total_width := LEVEL_WIDTH * TILE_SIZE
	var wall_thickness := 16.0
	var wall_height := 480.0

	# Left wall
	var left_wall := StaticBody2D.new()
	left_wall.name = "LeftWall"
	left_wall.position = Vector2(-wall_thickness * 0.5, -wall_height * 0.5)
	left_wall.collision_layer = 4
	add_child(left_wall)
	var left_col := CollisionShape2D.new()
	var left_shape := RectangleShape2D.new()
	left_shape.size = Vector2(wall_thickness, wall_height)
	left_col.shape = left_shape
	left_wall.add_child(left_col)

	# Right wall
	var right_wall := StaticBody2D.new()
	right_wall.name = "RightWall"
	right_wall.position = Vector2(total_width + wall_thickness * 0.5, -wall_height * 0.5)
	right_wall.collision_layer = 4
	add_child(right_wall)
	var right_col := CollisionShape2D.new()
	var right_shape := RectangleShape2D.new()
	right_shape.size = Vector2(wall_thickness, wall_height)
	right_col.shape = right_shape
	right_wall.add_child(right_col)

	# Death plane
	var death_plane := Area2D.new()
	death_plane.name = "DeathPlane"
	death_plane.position = Vector2(total_width * 0.5, 200.0)
	death_plane.collision_layer = 0
	death_plane.collision_mask = 1
	add_child(death_plane)
	var death_col := CollisionShape2D.new()
	var death_shape := RectangleShape2D.new()
	death_shape.size = Vector2(total_width + 200.0, 32.0)
	death_col.shape = death_shape
	death_plane.add_child(death_col)

	death_plane.body_entered.connect(func(body: Node2D):
		if body.is_in_group("player") and body.has_method("apply_hit"):
			var stats := GameManager.player_stats
			if stats:
				stats.take_damage(stats.life)
	)


func _create_exit() -> void:
	var exit := Area2D.new()
	exit.name = "LevelExit"
	add_child(exit)
	exit.position = Vector2((LEVEL_WIDTH - 2) * TILE_SIZE, -24.0)
	exit.collision_layer = 0
	exit.collision_mask = 1

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20.0, 48.0)
	col.shape = shape
	exit.add_child(col)

	# Visual — exit door
	var sprite := Sprite2D.new()
	sprite.name = "ExitSprite"
	var exit_tex_path := "res://Assets/Tiles/exit_door.png"
	if ResourceLoader.exists(exit_tex_path):
		sprite.texture = load(exit_tex_path) as Texture2D
	else:
		var img := Image.create(20, 48, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.15, 0.4, 0.15))
		for x in range(20):
			img.set_pixel(x, 0, Color(0.8, 0.7, 0.2))
			img.set_pixel(x, 47, Color(0.8, 0.7, 0.2))
		for y in range(48):
			img.set_pixel(0, y, Color(0.8, 0.7, 0.2))
			img.set_pixel(19, y, Color(0.8, 0.7, 0.2))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 2
	exit.add_child(sprite)

	# "EXIT" label — always visible since pass levels have no waves
	var label := Label.new()
	label.name = "ExitLabel"
	label.text = "→ EXIT →"
	label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-20, -34)
	label.z_index = 10
	exit.add_child(label)

	# Make exit glow green immediately (no waves to clear)
	sprite.modulate = Color(1.5, 2.0, 1.5)

	exit.body_entered.connect(_on_exit_entered)


func _on_exit_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return

	var destination = GameManager.get_meta("pass_destination") if GameManager.has_meta("pass_destination") else null

	if destination == null:
		# Fallback: return to overworld if no destination set
		GameManager.change_scene(GameConfig.SCENE_OVERWORLD)
		return

	if destination is String:
		# Inter-region pass — transition to the target region's overworld
		GameManager.current_region_id = destination
		GameManager.change_scene(GameConfig.SCENE_OVERWORLD)
	elif destination is Vector2i:
		# Intra-city pass — set the saved overworld cell so player spawns at destination screen
		GameManager.set_meta("saved_overworld_cell", destination)
		GameManager.change_scene(GameConfig.SCENE_OVERWORLD)
	else:
		# Unknown destination type — fallback to overworld
		GameManager.change_scene(GameConfig.SCENE_OVERWORLD)
