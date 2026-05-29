class_name LevelGenerator
extends Node2D
## Procedurally generates a side-scrolling level at runtime.
## Creates ground, platforms, ladders, enemy waves, pickups, and exit.

@export var level_type: LevelController.LevelType = LevelController.LevelType.STREET
@export var difficulty: LevelController.LevelDifficulty = LevelController.LevelDifficulty.EASY
@export var seed_value: int = 0  # 0 = random

var level_width: int
var platform_positions: Array[Vector2] = []
var level_controller: LevelController

const TILE_SIZE := 16


func _ready() -> void:
	if seed_value != 0:
		seed(seed_value)
	else:
		randomize()
	
	# Upgrade difficulty dynamically based on overworld threat level
	if GameManager.has_meta("last_poi_difficulty"):
		var diff_str: String = GameManager.get_meta("last_poi_difficulty")
		var diff_enum := LevelController.LevelDifficulty.EASY
		match diff_str:
			"easy": diff_enum = LevelController.LevelDifficulty.EASY
			"medium": diff_enum = LevelController.LevelDifficulty.MEDIUM
			"hard": diff_enum = LevelController.LevelDifficulty.HARD
			"very_hard": diff_enum = LevelController.LevelDifficulty.VERY_HARD
		
		if GameManager.has_meta("last_poi_threat"):
			var threat: float = GameManager.get_meta("last_poi_threat")
			var tier_increase := int(threat / 1.5)
			var new_diff_int := clampi(int(diff_enum) + tier_increase, 0, 3)
			difficulty = new_diff_int as LevelController.LevelDifficulty
			print("[LevelGenerator] Difficulty scaled by threat %f: Base=%s, Actual=%s" % [threat, diff_str, LevelController.LevelDifficulty.keys()[difficulty]])
		else:
			difficulty = diff_enum
	
	level_width = _get_level_width()
	generate()


func _get_level_width() -> int:
	match difficulty:
		LevelController.LevelDifficulty.EASY: return 40      # 640px
		LevelController.LevelDifficulty.MEDIUM: return 50    # 800px
		LevelController.LevelDifficulty.HARD: return 60      # 960px
		LevelController.LevelDifficulty.VERY_HARD: return 70 # 1120px
		_: return 50


func generate() -> void:
	_create_parallax_background()
	_create_ground()
	_create_platforms()
	_create_ladders()
	_create_boundaries()
	_setup_level_controller()
	_create_exit()
	_create_pickups()
	_spawn_side_scroller_npcs()
	
	# Music is handled by the AudioManager playlist — no per-level override needed.


func _create_parallax_background() -> void:
	var parallax := ParallaxManager.new()
	parallax.name = "ParallaxBackground"
	add_child(parallax)
	parallax.setup(level_type)


func _create_ground() -> void:
	var ground := StaticBody2D.new()
	ground.name = "Ground"
	add_child(ground)
	ground.position = Vector2(level_width * TILE_SIZE * 0.5, TILE_SIZE * 0.5)
	
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(level_width * TILE_SIZE, TILE_SIZE)
	col.shape = shape
	ground.add_child(col)
	
	# Visual — tile ground texture from assets
	var ground_tex_path := _get_ground_tex_path()
	var ground_tex: Texture2D = null
	if ResourceLoader.exists(ground_tex_path):
		ground_tex = load(ground_tex_path) as Texture2D
	
	if ground_tex:
		# Tile the ground sprite across the level width
		var tile_w := ground_tex.get_width()
		var x := -level_width * TILE_SIZE * 0.5
		while x < level_width * TILE_SIZE * 0.5:
			var s := Sprite2D.new()
			s.texture = ground_tex
			s.centered = false
			s.position = Vector2(x, -TILE_SIZE * 0.5)
			ground.add_child(s)
			x += tile_w
	else:
		# Fallback: solid color
		var sprite := Sprite2D.new()
		var img := Image.create(int(level_width * TILE_SIZE), TILE_SIZE, false, Image.FORMAT_RGBA8)
		img.fill(_get_ground_color())
		sprite.texture = ImageTexture.create_from_image(img)
		ground.add_child(sprite)
	
	ground.collision_layer = 4
	platform_positions.append(Vector2(level_width * TILE_SIZE * 0.5, 0.0))


func _get_ground_tex_path() -> String:
	match level_type:
		LevelController.LevelType.STREET:
			return "res://Assets/Tiles/tile_ground_street.png"
		LevelController.LevelType.CATHEDRAL:
			return "res://Assets/Tiles/tile_ground_cathedral.png"
		LevelController.LevelType.SEWER:
			return "res://Assets/Tiles/tile_ground_sewer.png"
		_:
			return "res://Assets/Tiles/tile_ground_street.png"


func _create_platforms() -> void:
	var platform_count: int
	match difficulty:
		LevelController.LevelDifficulty.EASY: platform_count = 3
		LevelController.LevelDifficulty.MEDIUM: platform_count = 5
		LevelController.LevelDifficulty.HARD: platform_count = 7
		_: platform_count = 8
	
	var heights := [40.0, 72.0, 104.0, 56.0, 88.0, 120.0, 48.0, 80.0]
	
	for i in platform_count:
		var plat_width := randf_range(64.0, 160.0)
		var x := randf_range(48.0, (level_width - 5) * TILE_SIZE)
		var y: float = -heights[i % heights.size()]
		
		var platform := StaticBody2D.new()
		platform.name = "Platform_%d" % i
		add_child(platform)
		platform.position = Vector2(x, y)
		
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(plat_width, 8.0)
		col.shape = shape
		col.one_way_collision = true  # Only blocks from above — can jump/climb through from below
		platform.add_child(col)
		
		# Visual — load tile_platform.png or fallback
		var sprite := Sprite2D.new()
		var plat_tex_path := "res://Assets/Tiles/tile_platform.png"
		if ResourceLoader.exists(plat_tex_path):
			var plat_tex := load(plat_tex_path) as Texture2D
			# Tile the platform texture across the platform width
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
			img.fill(_get_ground_color().lightened(0.1))
			sprite.texture = ImageTexture.create_from_image(img)
			platform.add_child(sprite)
		
		platform.collision_layer = 4  # Ground layer
		platform_positions.append(Vector2(x, y))
	
	# Add elevated platforms for cathedral levels (requires double jump to reach)
	_create_elevated_platforms()


func _create_elevated_platforms() -> void:
	## Generate elevated platforms in cathedral levels that require double jump to reach.
	if level_type != LevelController.LevelType.CATHEDRAL:
		return
	
	var elevated_count := randi_range(2, 4)
	
	for i in elevated_count:
		var plat_width := randf_range(48.0, 120.0)
		var x := randf_range(48.0, (level_width - 5) * TILE_SIZE)
		var y: float = -randf_range(
			float(GameConfig.CATHEDRAL_ELEVATED_MIN_HEIGHT),
			float(GameConfig.CATHEDRAL_ELEVATED_MAX_HEIGHT)
		)
		
		var platform := StaticBody2D.new()
		platform.name = "ElevatedPlatform_%d" % i
		add_child(platform)
		platform.position = Vector2(x, y)
		
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(plat_width, 8.0)
		col.shape = shape
		col.one_way_collision = true  # Only blocks from above — can jump/climb through from below
		platform.add_child(col)
		
		# Visual — load tile_platform.png or fallback
		var sprite := Sprite2D.new()
		var plat_tex_path := "res://Assets/Tiles/tile_platform.png"
		if ResourceLoader.exists(plat_tex_path):
			var plat_tex := load(plat_tex_path) as Texture2D
			# Tile the platform texture across the platform width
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
			img.fill(_get_ground_color().lightened(0.1))
			sprite.texture = ImageTexture.create_from_image(img)
			platform.add_child(sprite)
		
		platform.collision_layer = 4  # Ground layer
		platform_positions.append(Vector2(x, y))


func _create_ladders() -> void:
	var ladder_count := mini(3, platform_positions.size() - 1)
	
	for i in ladder_count:
		var plat_pos := platform_positions[i + 1]
		var ladder_x := plat_pos.x + randf_range(-32.0, 32.0)
		var ladder_height: float = absf(plat_pos.y) + 8.0
		var ladder_y: float = plat_pos.y + ladder_height * 0.5
		
		var ladder := Area2D.new()
		ladder.name = "Ladder_%d" % i
		add_child(ladder)
		ladder.position = Vector2(ladder_x, ladder_y)
		ladder.collision_layer = 8  # Ladder layer
		
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(8.0, ladder_height)
		col.shape = shape
		ladder.add_child(col)
		
		# Visual — load tile_ladder.png or fallback
		var sprite := Sprite2D.new()
		var ladder_tex_path := "res://Assets/Tiles/tile_ladder.png"
		if ResourceLoader.exists(ladder_tex_path):
			var ladder_tex := load(ladder_tex_path) as Texture2D
			# Tile the ladder vertically
			var lt_h := ladder_tex.get_height()
			var ly := -ladder_height * 0.5
			while ly < ladder_height * 0.5:
				var s := Sprite2D.new()
				s.texture = ladder_tex
				s.centered = false
				s.position = Vector2(-4, ly)
				ladder.add_child(s)
				ly += lt_h
		else:
			var img := Image.create(8, int(ladder_height), false, Image.FORMAT_RGBA8)
			img.fill(Color(0.55, 0.38, 0.2))
			sprite.texture = ImageTexture.create_from_image(img)
			ladder.add_child(sprite)


func _create_boundaries() -> void:
	## Add invisible walls on left/right edges and a death plane below.
	var total_width := level_width * TILE_SIZE
	var wall_thickness := 16.0
	var wall_height := 480.0  # Tall enough to cover any jump
	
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
	
	# Death plane (kills player if they fall below the level)
	var death_plane := Area2D.new()
	death_plane.name = "DeathPlane"
	death_plane.position = Vector2(total_width * 0.5, 200.0)
	death_plane.collision_layer = 0
	death_plane.collision_mask = 1  # Detect player
	add_child(death_plane)
	var death_col := CollisionShape2D.new()
	var death_shape := RectangleShape2D.new()
	death_shape.size = Vector2(total_width + 200.0, 32.0)
	death_col.shape = death_shape
	death_plane.add_child(death_col)
	
	death_plane.body_entered.connect(func(body: Node2D):
		if body.is_in_group("player") and body.has_method("apply_hit"):
			# Instant kill
			var stats := GameManager.player_stats
			if stats:
				stats.take_damage(stats.life)
	)


func _create_exit() -> void:
	var exit := Area2D.new()
	exit.name = "LevelExit"
	add_child(exit)
	exit.position = Vector2((level_width - 2) * TILE_SIZE, -24.0)
	exit.collision_layer = 0
	exit.collision_mask = 1  # Detect player
	
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20.0, 48.0)
	col.shape = shape
	exit.add_child(col)
	
	# Visual — load exit door sprite or generate fallback
	var sprite := Sprite2D.new()
	sprite.name = "ExitSprite"
	var exit_tex_path := "res://Assets/Tiles/exit_door.png"
	if ResourceLoader.exists(exit_tex_path):
		sprite.texture = load(exit_tex_path) as Texture2D
	else:
		var img := Image.create(20, 48, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.15, 0.4, 0.15))
		# Door frame (gold)
		for x in range(20):
			img.set_pixel(x, 0, Color(0.8, 0.7, 0.2))
			img.set_pixel(x, 47, Color(0.8, 0.7, 0.2))
		for y in range(48):
			img.set_pixel(0, y, Color(0.8, 0.7, 0.2))
			img.set_pixel(19, y, Color(0.8, 0.7, 0.2))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 2
	exit.add_child(sprite)
	
	# "EXIT" label above door
	var label := Label.new()
	label.name = "ExitLabel"
	label.text = "EXIT"
	label.add_theme_color_override("font_color", Color(0.2, 0.8, 0.2))
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-12, -34)
	label.z_index = 10
	exit.add_child(label)
	
	# Lock indicator (shown until level is cleared)
	var lock_label := Label.new()
	lock_label.name = "LockLabel"
	lock_label.text = "🔒 Clear all waves"
	lock_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.3))
	lock_label.add_theme_font_size_override("font_size", 6)
	lock_label.position = Vector2(-30, 26)
	lock_label.z_index = 10
	exit.add_child(lock_label)
	
	exit.body_entered.connect(_on_exit_entered)
	
	# Store reference to update visuals when level clears
	exit.set_meta("lock_label", lock_label)
	exit.set_meta("exit_sprite", sprite)
	
	# Connect to level_cleared to update exit visuals
	if level_controller:
		level_controller.level_cleared.connect(func():
			_unlock_exit(exit)
		)


func _on_exit_entered(body: Node2D) -> void:
	if body is PlayerSideScroller and level_controller and level_controller.is_cleared:
		if level_type == LevelController.LevelType.SEWER:
			# Sewer leads to the next region
			var region_mgr = get_node_or_null("/root/OverworldRegionManager")
			if region_mgr and region_mgr.has_method("advance_to_next_region"):
				region_mgr.advance_to_next_region()
			else:
				GameManager.change_scene(GameConfig.SCENE_OVERWORLD)
		else:
			GameManager.change_scene(GameConfig.SCENE_OVERWORLD)


func _unlock_exit(exit: Area2D) -> void:
	## Update exit visuals when level is cleared.
	if exit.has_meta("lock_label"):
		var lock_label: Label = exit.get_meta("lock_label")
		if is_instance_valid(lock_label):
			lock_label.text = "→ EXIT →"
			lock_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	if exit.has_meta("exit_sprite"):
		var spr: Sprite2D = exit.get_meta("exit_sprite")
		if is_instance_valid(spr):
			# Make door glow bright green
			spr.modulate = Color(1.5, 2.0, 1.5)


func _create_pickups() -> void:
	var pickup_count := randi_range(3, 6)
	for i in pickup_count:
		var plat_pos := platform_positions[randi() % platform_positions.size()]
		var px := clampf(plat_pos.x + randf_range(-32.0, 32.0), 16.0, (level_width - 2) * TILE_SIZE)
		var py := plat_pos.y - 16.0
		
		var pickup := Area2D.new()
		pickup.name = "Pickup_%d" % i
		add_child(pickup)
		pickup.position = Vector2(px, py)
		pickup.add_to_group("pickups")
		
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 6.0
		col.shape = shape
		pickup.add_child(col)
		
		var pickup_type := randi() % 3
		var color: Color
		var pickup_tex_path: String
		match pickup_type:
			0:
				color = Color(1.0, 0.2, 0.2)
				pickup_tex_path = "res://Assets/Items/pickup_health.png"
			1:
				color = Color(0.2, 0.5, 1.0)
				pickup_tex_path = "res://Assets/Items/pickup_ammo.png"
			_:
				color = Color(1.0, 0.85, 0.0)
				pickup_tex_path = "res://Assets/Items/pickup_coin.png"
		
		var sprite := Sprite2D.new()
		if ResourceLoader.exists(pickup_tex_path):
			sprite.texture = load(pickup_tex_path) as Texture2D
		else:
			var img := Image.create(10, 10, false, Image.FORMAT_RGBA8)
			img.fill(color)
			sprite.texture = ImageTexture.create_from_image(img)
		pickup.add_child(sprite)
		
		pickup.set_meta("pickup_type", pickup_type)
		pickup.body_entered.connect(_on_pickup_collected.bind(pickup, pickup_type))
	
	# Spawn FlourBag as a rare quest item (only in street levels, if player doesn't have it)
	_try_spawn_flour_bag()
	
	# Spawn sabbatical hidden items (rare, one per level type)
	_try_spawn_hidden_item()
	
	# Spawn crucifix (quest item for priest) in hard levels
	_try_spawn_crucifix()
	
	# Spawn double jump pickup in medium street levels
	_try_spawn_double_jump()


func _try_spawn_flour_bag() -> void:
	## Spawn the FlourBag quest item if the cake quest is active and player doesn't have it yet.
	if level_type != LevelController.LevelType.STREET:
		return
	var stats := GameManager.player_stats
	if stats and stats.has_item("FlourBag"):
		return
	# 40% chance to spawn in any street level
	if randf() > 0.4:
		return
	
	# Place on the highest/hardest-to-reach platform
	var best_plat := platform_positions[0]
	for pos in platform_positions:
		if pos.y < best_plat.y:  # Higher = more negative y
			best_plat = pos
	
	var flour := Area2D.new()
	flour.name = "FlourBag"
	add_child(flour)
	flour.position = Vector2(best_plat.x + randf_range(-20.0, 20.0), best_plat.y - 12.0)
	flour.collision_layer = 0
	flour.collision_mask = 1
	
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	col.shape = shape
	flour.add_child(col)
	
	# Flour bag sprite — load or fallback
	var sprite := Sprite2D.new()
	var flour_tex_path := "res://Assets/Items/item_flour_bag.png"
	if ResourceLoader.exists(flour_tex_path):
		sprite.texture = load(flour_tex_path) as Texture2D
	else:
		var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.95, 0.92, 0.85))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	flour.add_child(sprite)
	
	# Pulsing glow to make it stand out
	var label := Label.new()
	label.text = "?"
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-2, -14)
	label.z_index = 10
	flour.add_child(label)
	
	flour.body_entered.connect(func(body: Node2D):
		if body is PlayerSideScroller:
			var s := GameManager.player_stats
			if s:
				s.add_item("FlourBag")
			AudioManager.play_sfx("coin")
			flour.queue_free()
	)


func _try_spawn_hidden_item() -> void:
	## Spawn one of the sabbatical hidden items (very rare).
	var hidden_items := ["VintageWineBottle", "GoldenPocketWatch", "OperaTicketStub", "FamilyPhotograph", "SilverCigarCase"]
	# 15% chance per level
	if randf() > 0.15:
		return
	var stats := GameManager.player_stats
	if not stats:
		return
	# Pick a random item the player doesn't have yet
	var available: Array[String] = []
	for item in hidden_items:
		if not stats.has_item(item):
			available.append(item)
	if available.is_empty():
		return
	
	var item_name: String = available[randi() % available.size()]
	
	# Place in a hard-to-reach spot
	var best_plat := platform_positions[0]
	for pos in platform_positions:
		if pos.y < best_plat.y:
			best_plat = pos
	
	var item_pickup := Area2D.new()
	item_pickup.name = "HiddenItem_" + item_name
	add_child(item_pickup)
	item_pickup.position = Vector2(best_plat.x + randf_range(20.0, 60.0), best_plat.y - 12.0)
	item_pickup.collision_layer = 0
	item_pickup.collision_mask = 1
	
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	col.shape = shape
	item_pickup.add_child(col)
	
	# Golden sparkle sprite
	var sprite := Sprite2D.new()
	var img := Image.create(10, 10, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.9, 0.75, 0.1))
	# Diamond shape
	for x in range(10):
		for y in range(10):
			var dx := absf(x - 4.5)
			var dy := absf(y - 4.5)
			if dx + dy > 5.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	item_pickup.add_child(sprite)
	
	# "!" indicator
	var label := Label.new()
	label.text = "✦"
	label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-2, -12)
	label.z_index = 10
	item_pickup.add_child(label)
	
	item_pickup.body_entered.connect(func(body: Node2D):
		if body is PlayerSideScroller:
			var s := GameManager.player_stats
			if s:
				s.add_item(item_name)
			AudioManager.play_sfx("levelup")
			item_pickup.queue_free()
	)


func _try_spawn_crucifix() -> void:
	## Spawn the crucifix quest item in hard/very_hard difficulty levels.
	# Only spawn in cathedral levels (thematic fit) or hard street levels
	if level_type != LevelController.LevelType.CATHEDRAL and level_type != LevelController.LevelType.STREET:
		return
	if difficulty < LevelController.LevelDifficulty.HARD:
		return
	
	var stats := GameManager.player_stats
	if not stats:
		return
	# Don't spawn if player already has it or the key
	if stats.has_item("Crucifix") or stats.has_item("SewerKey"):
		return
	
	# 30% chance to spawn in hard levels
	if randf() > 0.3:
		return
	
	# Find the highest platform (crucifix should be hard to reach)
	var best_plat := platform_positions[0]
	for pos in platform_positions:
		if pos.y < best_plat.y:  # Higher = more negative y
			best_plat = pos
	
	var crucifix := Area2D.new()
	crucifix.name = "Crucifix"
	add_child(crucifix)
	crucifix.position = Vector2(best_plat.x + randf_range(-16.0, 16.0), best_plat.y - 12.0)
	crucifix.collision_layer = 0
	crucifix.collision_mask = 1
	
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	col.shape = shape
	crucifix.add_child(col)
	
	# Crucifix sprite — load from assets or fallback
	var sprite := Sprite2D.new()
	var crucifix_tex_path := "res://Assets/Items/item_crucifix.png"
	if ResourceLoader.exists(crucifix_tex_path):
		sprite.texture = load(crucifix_tex_path) as Texture2D
	else:
		var img := Image.create(10, 14, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.75, 0.75, 0.8))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	crucifix.add_child(sprite)
	
	# "?" indicator (quest item)
	var label := Label.new()
	label.text = "✝"
	label.add_theme_color_override("font_color", Color(0.8, 0.85, 1.0))
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-2, -14)
	label.z_index = 10
	crucifix.add_child(label)
	
	crucifix.body_entered.connect(func(body: Node2D):
		if body is PlayerSideScroller:
			var s := GameManager.player_stats
			if s:
				s.add_item("Crucifix")
			AudioManager.play_sfx("coin")
			crucifix.queue_free()
	)


func _try_spawn_double_jump() -> void:
	## Spawn the DoubleJump pickup if player doesn't have it.
	## Spawns in medium-difficulty street levels, OR any street level near the start area.
	if level_type != LevelController.LevelType.STREET:
		return
	var stats := GameManager.player_stats
	if stats and stats.has_item("DoubleJump"):
		return
	# Spawn on medium difficulty OR easy difficulty (for levels near start)
	if difficulty != LevelController.LevelDifficulty.MEDIUM and difficulty != LevelController.LevelDifficulty.EASY:
		return
	
	# Place on a tall/high platform to encourage exploration
	var sorted_plats := platform_positions.duplicate()
	sorted_plats.sort_custom(func(a: Vector2, b: Vector2): return a.y < b.y)
	# Pick a high platform (top quarter of sorted list — lowest y = highest position)
	var high_index := maxi(0, int(sorted_plats.size() * 0.25))
	var target_plat: Vector2 = sorted_plats[high_index]
	
	var dj_pickup := Area2D.new()
	dj_pickup.name = "DoubleJumpPickup"
	add_child(dj_pickup)
	dj_pickup.position = Vector2(target_plat.x + randf_range(-20.0, 20.0), target_plat.y - 12.0)
	dj_pickup.collision_layer = 0
	dj_pickup.collision_mask = 1
	
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	col.shape = shape
	dj_pickup.add_child(col)
	
	# Double jump sprite — load or fallback to cyan 12x12
	var sprite := Sprite2D.new()
	var dj_tex_path := "res://Assets/Items/item_double_jump.png"
	if ResourceLoader.exists(dj_tex_path):
		sprite.texture = load(dj_tex_path) as Texture2D
	else:
		var img := Image.create(12, 12, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.0, 1.0, 1.0))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 5
	dj_pickup.add_child(sprite)
	
	# Pulsing "⬆⬆" indicator in cyan
	var label := Label.new()
	label.text = "⬆⬆"
	label.add_theme_color_override("font_color", Color(0.0, 1.0, 1.0))
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-6, -14)
	label.z_index = 10
	dj_pickup.add_child(label)
	
	dj_pickup.body_entered.connect(func(body: Node2D):
		if body is PlayerSideScroller:
			var s := GameManager.player_stats
			if s:
				s.add_item("DoubleJump")
			AudioManager.play_sfx("coin")
			AbilityCelebration.celebrate("Double Jump", "Press Jump again mid-air!")
			dj_pickup.queue_free()
	)


func _on_pickup_collected(body: Node2D, pickup: Area2D, pickup_type: int) -> void:
	if not body is PlayerSideScroller:
		return
	var stats := GameManager.player_stats
	if not stats:
		return
	
	match pickup_type:
		0: stats.heal(GameConfig.HEALTH_POTION_AMOUNT)
		1: stats.restore_ammo(GameConfig.AMMO_BOX_AMOUNT)
		2: stats.add_cash(5)
	
	AudioManager.play_sfx("coin")
	pickup.queue_free()


func _setup_level_controller() -> void:
	level_controller = LevelController.new()
	level_controller.level_type = level_type
	level_controller.difficulty = difficulty
	level_controller.level_name = "%s_%s" % [LevelController.LevelType.keys()[level_type], LevelController.LevelDifficulty.keys()[difficulty]]
	add_child(level_controller)
	
	var wave_data := _generate_waves()
	
	# Add boss wave at the end for medium+ difficulty, OR always for the SEWER level (the final level type)
	if difficulty >= LevelController.LevelDifficulty.MEDIUM or level_type == LevelController.LevelType.SEWER:
		var boss_wave := _generate_boss_wave()
		wave_data.append(boss_wave)
	
	level_controller.initialize_waves(wave_data)
	level_controller.start_waves()
	
	# Add boss health bar UI
	var boss_bar := BossHealthBar.new()
	boss_bar.name = "BossHealthBar"
	add_child(boss_bar)
	
	# Add defeat screen
	var defeat := _create_defeat_screen()
	add_child(defeat)
	
	# Connect player death to defeat screen
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p is PlayerSideScroller and p.has_signal("died"):
			p.died.connect(defeat.show_defeat)


func _generate_waves() -> Array[Dictionary]:
	var wave_configs: Array
	match difficulty:
		LevelController.LevelDifficulty.EASY:
			wave_configs = [[2], [1], [2]]
		LevelController.LevelDifficulty.MEDIUM:
			wave_configs = [[2], [2], [3], [1]]
		LevelController.LevelDifficulty.HARD:
			wave_configs = [[3], [2], [3], [3], [2]]
		_:
			wave_configs = [[3], [3], [4], [3], [3]]
	
	var enemy_pool := _get_enemy_pool()
	
	var waves: Array[Dictionary] = []
	for w in wave_configs.size():
		var enemy_count: int = wave_configs[w][0]
		var wave := {
			"enemy_scenes": [] as Array,
			"spawn_positions": [] as Array,
			"xp_bonus": 5 * (w + 1),
			"cash_bonus": 3 * (w + 1),
		}
		
		for e in enemy_count:
			var enemy_type: String = enemy_pool[randi() % enemy_pool.size()]
			wave["enemy_scenes"].append(enemy_type)
			# Spawn enemies on the ground (index 0 in platform_positions is always ground)
			var ground_pos := platform_positions[0]
			# Spread enemies across the level width
			var spawn_x := clampf(
				ground_pos.x + randf_range(-float(level_width * TILE_SIZE) * 0.35, float(level_width * TILE_SIZE) * 0.35),
				48.0, (level_width - 4) * TILE_SIZE
			)
			# Ground surface is at y=0; spawn 1px above so move_and_slide snaps to floor
			var spawn_y := -1.0
			wave["spawn_positions"].append(Vector2(spawn_x, spawn_y))
		
		waves.append(wave)
	
	return waves


func _get_enemy_pool() -> Array[String]:
	match level_type:
		LevelController.LevelType.STREET:
			match difficulty:
				LevelController.LevelDifficulty.EASY:
					return ["StreetBrute"] + _get_flying_variants(1, 2) + _get_magic_variants(1, 1)
				LevelController.LevelDifficulty.MEDIUM:
					return ["StreetBrute", "RazorHound"] + _get_flying_variants(1, 4) + _get_magic_variants(1, 3)
				_:  # HARD, VERY_HARD
					return ["StreetBrute", "RiotEnforcer", "RazorHound"] + _get_flying_variants(1, 8) + _get_magic_variants(1, 6)
		LevelController.LevelType.CATHEDRAL:
			return ["SmokeMystic", "FloatingWatcher"] + _get_flying_variants(9, 6) + _get_magic_variants(7, 7)
		LevelController.LevelType.SEWER:
			return ["SewerCrawler", "BoneSoldier", "SmokeMystic"] + _get_flying_variants(15, 6) + _get_magic_variants(14, 7)
		_:
			return ["StreetBrute"]


func _get_flying_variants(start := 1, count := 20) -> Array[String]:
	var result: Array[String] = []
	for i in start..start + count - 1:
		if i > 20:
			break
		result.append("Flying%02d" % i)
	return result


func _get_magic_variants(start := 1, count := 20) -> Array[String]:
	var result: Array[String] = []
	for i in start..start + count - 1:
		if i > 20:
			break
		result.append("Magic%02d" % i)
	return result


func create_enemy_instance(enemy_type: String) -> Node2D:
	var script_path: String
	var collision_size := Vector2(12.0, 24.0)
	var collision_mask_value := 4

	match enemy_type:
		"StreetBrute":
			script_path = "res://scripts/enemy/street_brute.gd"
		"RiotEnforcer":
			script_path = "res://scripts/enemy/riot_enforcer.gd"
		"RazorHound":
			script_path = "res://scripts/enemy/razor_hound.gd"
			collision_size = Vector2(12.0, 12.0)
		"BoneSoldier":
			script_path = "res://scripts/enemy/bone_soldier.gd"
		"SmokeMystic":
			script_path = "res://scripts/enemy/smoke_mystic.gd"
		"SewerCrawler":
			script_path = "res://scripts/enemy/sewer_crawler.gd"
			collision_size = Vector2(12.0, 12.0)
		"FloatingWatcher":
			script_path = "res://scripts/enemy/floating_watcher.gd"
		_:
			if enemy_type.begins_with("Flying"):
				script_path = "res://scripts/enemy/flying_enemy.gd"
				collision_mask_value = 0
				collision_size = Vector2(12.0, 12.0)
			elif enemy_type.begins_with("Magic"):
				script_path = "res://scripts/enemy/magic_enemy.gd"
			else:
				script_path = "res://scripts/enemy/street_brute.gd"

	var enemy := CharacterBody2D.new()
	var script_res := load(script_path)
	if script_res == null:
		push_error("LevelGenerator: Failed to load enemy script '%s'" % script_path)
		enemy.queue_free()
		return null
	enemy.set_script(script_res)
	enemy.name = enemy_type

	# Collision layer 2 = Enemy
	enemy.collision_layer = 2
	enemy.collision_mask = collision_mask_value

	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -collision_size.y * 0.5)
	# Don't assign texture here — let _setup_sprite() in enemy_base.gd handle it
	enemy.add_child(sprite)
	
	# CollisionShape2D child (offset so origin is at feet)
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	col.position = Vector2(0, -collision_size.y * 0.5)
	var shape := RectangleShape2D.new()
	shape.size = collision_size
	col.shape = shape
	enemy.add_child(col)
	
	# AnimationPlayer (required by EnemyBase)
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	enemy.add_child(anim)
	
	return enemy


func _get_ground_color() -> Color:
	match level_type:
		LevelController.LevelType.STREET:
			return Color(0.55, 0.23, 0.23)
		LevelController.LevelType.CATHEDRAL:
			return Color(0.35, 0.35, 0.42)
		LevelController.LevelType.SEWER:
			return Color(0.17, 0.23, 0.13)
		_:
			return Color(0.4, 0.4, 0.4)


func _generate_boss_wave() -> Dictionary:
	var boss_names := ["TONY THE BUTCHER", "SISTER CARMELA", "THE DOCK KING", "IRON MIKE", "THE RAT KING"]
	var boss_name: String = boss_names[randi() % boss_names.size()]
	
	var spawn_pos := Vector2(level_width * TILE_SIZE * 0.7, -32.0)
	
	return {
		"enemy_scenes": ["Boss"] as Array,
		"spawn_positions": [spawn_pos] as Array,
		"xp_bonus": 50,
		"cash_bonus": 25,
		"is_boss_wave": true,
		"boss_name": boss_name,
	}


func create_boss_instance(boss_name: String) -> Node2D:
	var boss := CharacterBody2D.new()
	if boss_name == "FINAL MAESTRO":
		boss.set_script(load("res://scripts/bosses/final_maestro.gd"))
	else:
		boss.set_script(load("res://scripts/enemy/boss_enemy.gd"))
	boss.name = "Boss"
	boss.collision_layer = 2
	boss.collision_mask = 4
	
	# Boss sprite (larger, 32x48)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var img := Image.create(32, 48, false, Image.FORMAT_RGBA8)
	# Dark body with red accents
	img.fill(Color(0.15, 0.1, 0.1))
	# Red eyes
	for x in range(10, 14):
		for y in range(8, 12):
			img.set_pixel(x, y, Color(0.9, 0.1, 0.1))
	for x in range(18, 22):
		for y in range(8, 12):
			img.set_pixel(x, y, Color(0.9, 0.1, 0.1))
	# Shoulder pads
	for x in range(2, 8):
		for y in range(14, 20):
			img.set_pixel(x, y, Color(0.4, 0.2, 0.1))
	for x in range(24, 30):
		for y in range(14, 20):
			img.set_pixel(x, y, Color(0.4, 0.2, 0.1))
	var tex := ImageTexture.create_from_image(img)
	sprite.texture = tex
	boss.add_child(sprite)
	
	# Collision
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24.0, 40.0)
	col.shape = shape
	boss.add_child(col)
	
	# AnimationPlayer (required by EnemyBase)
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	boss.add_child(anim)
	
	return boss


func _create_defeat_screen() -> CanvasLayer:
	var defeat := CanvasLayer.new()
	defeat.name = "DefeatScreen"
	defeat.layer = 90
	defeat.set_script(load("res://scripts/ui/defeat_screen.gd"))
	
	# Must process while paused so buttons work
	defeat.process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Dark overlay
	var overlay := ColorRect.new()
	overlay.name = "Overlay"
	overlay.color = Color(0.0, 0.0, 0.0, 0.75)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	defeat.add_child(overlay)
	
	var center := CenterContainer.new()
	center.name = "CenterContainer"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	defeat.add_child(center)
	
	var vbox := VBoxContainer.new()
	vbox.name = "VBoxContainer"
	vbox.add_theme_constant_override("separation", 6)
	center.add_child(vbox)
	
	var title := Label.new()
	title.name = "TitleLabel"
	title.text = "DEFEATED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
	title.add_theme_font_size_override("font_size", 14)
	vbox.add_child(title)
	
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(spacer)
	
	var retry := Button.new()
	retry.name = "RetryButton"
	retry.text = "Retry"
	retry.add_theme_font_size_override("font_size", 10)
	vbox.add_child(retry)
	
	var menu := Button.new()
	menu.name = "MenuButton"
	menu.text = "Main Menu"
	menu.add_theme_font_size_override("font_size", 10)
	vbox.add_child(menu)
	
	return defeat


func _spawn_side_scroller_npcs() -> void:
	if platform_positions.is_empty():
		return
		
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry == null:
		return
		
	var current_reg := "city_center"
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and "current_region_id" in region_mgr:
		current_reg = region_mgr.current_region_id
	elif get_node_or_null("/root/GameManager") and "current_region_id" in get_node_or_null("/root/GameManager"):
		current_reg = get_node_or_null("/root/GameManager").current_region_id
		
	var ss_npcs: Array = []
	for npc_id in registry.placements:
		var entry: Dictionary = registry.placements[npc_id]
		if entry.get("context", "") == "SideScrollerMission":
			var entry_reg: String = entry.get("region_id", "")
			if entry_reg == "" or entry_reg == current_reg:
				ss_npcs.append(entry)
				
	if ss_npcs.is_empty():
		return
		
	print("[LevelGenerator] Spawning SideScrollerMission NPCs for region '%s' (found %d eligible NPCs)" % [current_reg, ss_npcs.size()])
		
	var rng_ss := RandomNumberGenerator.new()
	rng_ss.seed = hash(level_type) + difficulty + seed_value
	
	var count := rng_ss.randi_range(1, 3)
	for i in range(count):
		var entry = ss_npcs[rng_ss.randi() % ss_npcs.size()]
		var npc_id: String = entry.get("npc_id", "")
		
		var plat_idx := rng_ss.randi_range(1, platform_positions.size() - 1) if platform_positions.size() > 1 else 0
		var plat_pos := platform_positions[plat_idx]
		
		var npc := CharacterBody2D.new()
		npc.set_script(load("res://scripts/npc/procedural_npc.gd"))
		npc.name = "NPC_" + npc_id
		npc.position = Vector2(plat_pos.x, plat_pos.y - 16)
		npc.collision_layer = 0
		npc.collision_mask = 0
		npc.add_to_group("npcs")
		
		var display_name: String = entry.get("npc_id", npc_id).capitalize()
		npc.set("npc_name", display_name)
		npc.set("npc_id", npc_id)
		
		# Placeholder Sprite2D (hidden — NPCAppearance draws the character)
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		sprite.visible = false
		npc.add_child(sprite)
		# Procedural appearance — unique look seeded from npc_id
		var appearance_script := load("res://scripts/npc/npc_appearance.gd")
		if appearance_script:
			var appearance := Node2D.new()
			appearance.set_script(appearance_script)
			appearance.set("appearance_seed", hash(npc_id))
			appearance.z_index = 4
			npc.add_child(appearance)
		
		var name_label := Label.new()
		name_label.text = display_name
		name_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.8))
		name_label.add_theme_font_size_override("font_size", 7)
		name_label.position = Vector2(-20, -18)
		name_label.z_index = 10
		npc.add_child(name_label)
		
		var bubble := Label.new()
		bubble.name = "SpeechBubble"
		bubble.text = "💬"
		bubble.add_theme_font_size_override("font_size", 10)
		bubble.position = Vector2(6, -16)
		bubble.z_index = 10
		npc.add_child(bubble)
		
		var area := Area2D.new()
		area.name = "InteractionArea"
		area.collision_layer = 0
		area.collision_mask = 1
		npc.add_child(area)
		
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 28.0
		col.shape = shape
		area.add_child(col)
		
		add_child(npc)
