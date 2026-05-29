class_name OverworldScreenGenerator
extends Node2D
## Generates the visual content for a single overworld screen.
## Creates roads, buildings, parks, decorations, POIs, and collision.

const TILE_SIZE := 16
const SCREEN_WIDTH := 2560
const SCREEN_HEIGHT := 480
const TILES_X := 160  # SCREEN_WIDTH / TILE_SIZE
const TILES_Y := 30   # SCREEN_HEIGHT / TILE_SIZE

var screen_col: int
var screen_row: int
var screen_type: int
var rng: RandomNumberGenerator


## Tracks NPC IDs spawned by this generator to avoid duplicates.
var _spawned_npc_ids: Dictionary = {}


func setup(col: int, row: int, type: int, seed_val: int = 0) -> void:
	screen_col = col
	screen_row = row
	screen_type = type
	rng = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(col, row)) if seed_val == 0 else seed_val
	generate()
	_spawn_registry_npcs()


func generate() -> void:
	_create_ground()
	_create_roads()
	_create_buildings()
	_create_decorations()
	_create_boundaries()


func _spawn_registry_npcs() -> void:
	## Query PlacementRegistry for NPCs assigned to this screen and instantiate them.
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry == null:
		return

	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr == null:
		return

	var region_id: String = region_mgr.current_region_id
	var placements: Array = registry.get_placements_for_screen(region_id, screen_col, screen_row)

	var rescue_mgr = get_node_or_null("/root/RescueEventManager")

	for record in placements:
		var npc_id: String = record.get("npc_id", "")
		if npc_id.is_empty():
			continue

		# Skip permanently dead NPCs (permadeath from rescue events)
		if rescue_mgr and rescue_mgr.is_npc_dead(npc_id):
			print_debug("Skipping dead NPC: %s" % npc_id)
			continue

		# Skip NPCs already spawned by other means (e.g. overworld_scene hardcoded spawns)
		if _is_npc_already_present(npc_id):
			continue

		var scene_path: String = record.get("scene_path", "")
		if scene_path.is_empty():
			push_warning("OverworldScreenGenerator: No scene_path for NPC '%s', skipping." % npc_id)
			continue

		if not ResourceLoader.exists(scene_path):
			push_warning("OverworldScreenGenerator: Scene not found at '%s' for NPC '%s'." % [scene_path, npc_id])
			continue

		var packed_scene: PackedScene = load(scene_path)
		if packed_scene == null:
			push_warning("OverworldScreenGenerator: Failed to load scene '%s' for NPC '%s'." % [scene_path, npc_id])
			continue

		var npc_instance: Node2D = packed_scene.instantiate()
		npc_instance.name = "NPC_" + npc_id

		# For mobile NPCs, check if their schedule says they should be on this screen right now.
		# The NPC script exposes is_on_screen() for this purpose.
		if npc_instance.has_method("is_on_screen"):
			if not npc_instance.is_on_screen(screen_col, screen_row):
				npc_instance.queue_free()
				continue

		# Position the NPC at screen center as default; the scene itself may override via its own _ready
		npc_instance.position = Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT * 0.5)

		add_child(npc_instance)
		_spawned_npc_ids[npc_id] = true


func _is_npc_already_present(npc_id: String) -> bool:
	## Check if an NPC with this id is already a child of this generator or its parent.
	if _spawned_npc_ids.has(npc_id):
		return true

	# Check children of this node
	var target_name := "NPC_" + npc_id
	if find_child(target_name, true, false) != null:
		return true

	# Check siblings (other children of our parent) in case the NPC was spawned externally
	var parent_node := get_parent()
	if parent_node and parent_node.find_child(target_name, true, false) != null:
		return true

	return false


func _create_ground() -> void:
	var ground_color := _get_ground_color()
	# Create a small colored image and scale it to fill the screen
	# (Same approach as player sprite which renders correctly)
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(ground_color)
	var tex := ImageTexture.create_from_image(img)
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.centered = false  # Position from top-left corner
	sprite.position = Vector2.ZERO
	sprite.scale = Vector2(SCREEN_WIDTH / 4.0, SCREEN_HEIGHT / 4.0)
	sprite.z_index = -10
	sprite.z_as_relative = false
	add_child(sprite)


func _create_roads() -> void:
	# Horizontal road through the middle
	var road_y := SCREEN_HEIGHT / 2 - 24
	_draw_road_h(0, road_y, SCREEN_WIDTH, 48)
	
	# Vertical roads at intervals
	var road_spacing := SCREEN_WIDTH / 4
	for i in range(1, 4):
		var road_x := i * road_spacing - 24
		_draw_road_v(road_x, 0, 48, SCREEN_HEIGHT)
	
	# Additional roads based on screen type
	match screen_type:
		OverworldGrid.ScreenType.COMMERCIAL:
			# Extra horizontal road
			_draw_road_h(0, SCREEN_HEIGHT / 4 - 16, SCREEN_WIDTH, 32)
		OverworldGrid.ScreenType.INDUSTRIAL:
			# Wider main road
			_draw_road_h(0, road_y - 16, SCREEN_WIDTH, 80)


func _draw_road_h(x: int, y: int, width: int, height: int) -> void:
	var road_color := Color(0.22, 0.22, 0.25)
	# Road body
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(x, y),
		Vector2(x + width, y),
		Vector2(x + width, y + height),
		Vector2(x, y + height),
	])
	poly.color = road_color
	poly.z_index = -8
	add_child(poly)
	
	# Center line (yellow dashed) - simplified as solid yellow line
	var center_line := Polygon2D.new()
	var cy := y + height / 2
	center_line.polygon = PackedVector2Array([
		Vector2(x, cy),
		Vector2(x + width, cy),
		Vector2(x + width, cy + 2),
		Vector2(x, cy + 2),
	])
	center_line.color = Color(0.8, 0.75, 0.2)
	center_line.z_index = -7
	add_child(center_line)


func _draw_road_v(x: int, y: int, width: int, height: int) -> void:
	var road_color := Color(0.22, 0.22, 0.25)
	# Road body
	var poly := Polygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(x, y),
		Vector2(x + width, y),
		Vector2(x + width, y + height),
		Vector2(x, y + height),
	])
	poly.color = road_color
	poly.z_index = -8
	add_child(poly)
	
	# Center line (yellow)
	var center_line := Polygon2D.new()
	var cx := x + width / 2
	center_line.polygon = PackedVector2Array([
		Vector2(cx, y),
		Vector2(cx + 2, y),
		Vector2(cx + 2, y + height),
		Vector2(cx, y + height),
	])
	center_line.color = Color(0.8, 0.75, 0.2)
	center_line.z_index = -7
	add_child(center_line)


func _create_buildings() -> void:
	if screen_type == OverworldGrid.ScreenType.WATER or screen_type == OverworldGrid.ScreenType.PARK:
		return
	
	# Place buildings in the blocks between roads
	var road_y := SCREEN_HEIGHT / 2 - 24
	var road_spacing := SCREEN_WIDTH / 4
	
	# Top row of buildings (above horizontal road)
	_place_building_row(0, 0, SCREEN_WIDTH, road_y - 8, road_spacing)
	# Bottom row of buildings (below horizontal road)
	_place_building_row(0, road_y + 56, SCREEN_WIDTH, SCREEN_HEIGHT - (road_y + 56), road_spacing)


func _place_building_row(start_x: int, start_y: int, total_width: int, row_height: int, road_spacing: int) -> void:
	if row_height < 32:
		return
	
	var x := start_x + 8
	while x < start_x + total_width - 48:
		# Skip road intersections
		var in_road := false
		for i in range(1, 4):
			var rx := i * road_spacing - 24
			if x + 32 > rx and x < rx + 48:
				in_road = true
				x = rx + 56
				break
		if in_road:
			continue
		
		var bw := rng.randi_range(32, 80)
		var bh := rng.randi_range(mini(32, row_height - 8), mini(row_height - 8, 120))
		
		if x + bw > start_x + total_width - 8:
			break
		
		_create_single_building(x, start_y + 4, bw, bh)
		x += bw + rng.randi_range(4, 12)


func _create_single_building(bx: int, by: int, bw: int, bh: int) -> void:
	var palette := _get_building_palette()
	var color: Color = palette[rng.randi() % palette.size()]
	var img := Image.create(bw, bh, false, Image.FORMAT_RGBA8)
	img.fill(color)
	
	_apply_building_window_pattern(img, color)
	_apply_building_detail(img, bw, bh, color)
	_apply_building_outline(img, color)

	var tex := ImageTexture.create_from_image(img)
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = Vector2(bx + bw * 0.5, by + bh * 0.5)
	sprite.z_index = -5
	add_child(sprite)
	
	# Collision
	var body := StaticBody2D.new()
	body.position = Vector2(bx + bw * 0.5, by + bh * 0.5)
	body.collision_layer = 4
	add_child(body)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(bw, bh)
	col.shape = shape
	body.add_child(col)

func _get_building_palette() -> Array:
	match screen_type:
		OverworldGrid.ScreenType.RESIDENTIAL:
			return [
				Color(0.62, 0.37, 0.25),
				Color(0.44, 0.30, 0.22),
				Color(0.52, 0.44, 0.34),
			]
		OverworldGrid.ScreenType.COMMERCIAL:
			return [
				Color(0.20, 0.24, 0.33),
				Color(0.16, 0.18, 0.26),
				Color(0.30, 0.30, 0.40),
			]
		OverworldGrid.ScreenType.INDUSTRIAL:
			return [
				Color(0.38, 0.34, 0.28),
				Color(0.26, 0.26, 0.24),
				Color(0.28, 0.30, 0.26),
			]
		OverworldGrid.ScreenType.CATHEDRAL:
			return [
				Color(0.42, 0.45, 0.48),
				Color(0.34, 0.36, 0.39),
				Color(0.26, 0.28, 0.32),
			]
		OverworldGrid.ScreenType.DOCK:
			return [
				Color(0.38, 0.29, 0.20),
				Color(0.30, 0.28, 0.24),
				Color(0.24, 0.30, 0.30),
			]
		OverworldGrid.ScreenType.SEWER_DISTRICT:
			return [
				Color(0.18, 0.22, 0.18),
				Color(0.16, 0.18, 0.20),
				Color(0.14, 0.16, 0.18),
			]
		_:
			return [
				Color(0.55, 0.23, 0.23),
				Color(0.42, 0.26, 0.15),
				Color(0.35, 0.35, 0.42),
				Color(0.30, 0.20, 0.20),
			]

func _apply_building_window_pattern(img: Image, base_color: Color) -> void:
	var bw := img.get_width()
	var bh := img.get_height()
	var spacing_x := 10 if screen_type == OverworldGrid.ScreenType.COMMERCIAL else 12
	var spacing_y := 12 if screen_type == OverworldGrid.ScreenType.COMMERCIAL else 14
	for wx in range(4, bw - 4, spacing_x):
		for wy in range(4, bh - 4, spacing_y):
			var lit := rng.randf() < 0.7
			var wc := Color(0.92, 0.88, 0.45, 0.85) if lit else Color(0.18, 0.18, 0.22, 0.55)
			for dx in range(mini(3, bw - wx)):
				for dy in range(mini(4, bh - wy)):
					if wx + dx < bw and wy + dy < bh:
						img.set_pixel(wx + dx, wy + dy, wc)

func _apply_building_detail(img: Image, bw: int, bh: int, base_color: Color) -> void:
	if screen_type == OverworldGrid.ScreenType.CATHEDRAL:
		_draw_gothic_cross(img, bw, bh)
	elif screen_type == OverworldGrid.ScreenType.INDUSTRIAL:
		_draw_smokestack(img, bw, bh)
	elif screen_type == OverworldGrid.ScreenType.DOCK:
		_draw_shipping_crates(img, bw, bh)
	elif screen_type == OverworldGrid.ScreenType.SEWER_DISTRICT:
		_draw_pipe_vent(img, bw, bh)
	elif screen_type == OverworldGrid.ScreenType.COMMERCIAL:
		_draw_neon_sign(img, bw, bh)
	elif screen_type == OverworldGrid.ScreenType.RESIDENTIAL:
		_draw_rooftop_garden(img, bw, bh)
	elif rng.randf() < 0.12:
		_draw_rooftop_garden(img, bw, bh)

func _apply_building_outline(img: Image, base_color: Color) -> void:
	var bw := img.get_width()
	var bh := img.get_height()
	for px in range(bw):
		img.set_pixel(px, 0, base_color.darkened(0.42))
		if bh > 1:
			img.set_pixel(px, bh - 1, base_color.darkened(0.42))
	for py in range(bh):
		img.set_pixel(0, py, base_color.darkened(0.42))
		if bw > 1:
			img.set_pixel(bw - 1, py, base_color.darkened(0.42))

func _draw_neon_sign(img: Image, bw: int, bh: int) -> void:
	var sign_width := int(mini(12, bw - 8))
	var sign_height := 4
	var sign_x := int(bw / 2 - sign_width / 2)
	var sign_y := int(mini(8, bh - 10))
	for x in range(sign_x, sign_x + sign_width):
		for y in range(sign_y, sign_y + sign_height):
			img.set_pixel(x, y, Color(0.88, 0.24, 0.34))
	for x in range(sign_x + 1, sign_x + sign_width - 1, 2):
		img.set_pixel(x, sign_y + 1, Color(0.98, 0.85, 0.24))

func _draw_smokestack(img: Image, bw: int, bh: int) -> void:
	var stack_width := int(mini(6, bw / 4))
	var stack_height := int(mini(18, bh / 3))
	var stack_x := int(bw - stack_width - 4)
	var stack_y := int(bh - stack_height - 4)
	for x in range(stack_x, stack_x + stack_width):
		for y in range(stack_y, stack_y + stack_height):
			img.set_pixel(x, y, Color(0.15, 0.15, 0.15))
	for y in range(stack_y, stack_y + stack_height, 4):
		for x in range(stack_x + 1, stack_x + stack_width - 1):
			img.set_pixel(x, y, Color(0.3, 0.3, 0.3))

func _draw_shipping_crates(img: Image, bw: int, bh: int) -> void:
	var crate_w := mini(10, bw - 8)
	var crate_h := 6
	var crate_x := 4
	var crate_y := bh - crate_h - 4
	for x in range(crate_x, crate_x + crate_w):
		for y in range(crate_y, crate_y + crate_h):
			img.set_pixel(x, y, Color(0.45, 0.33, 0.20))
	for x in range(crate_x + 1, crate_x + crate_w - 1):
		img.set_pixel(x, crate_y + 2, Color(0.35, 0.25, 0.16))

func _draw_pipe_vent(img: Image, bw: int, bh: int) -> void:
	var pipe_x := 4
	var pipe_y := bh - 10
	for x in range(pipe_x, pipe_x + 4):
		for y in range(pipe_y, pipe_y + 8):
			img.set_pixel(x, y, Color(0.22, 0.22, 0.24))
	for x in range(pipe_x + 5, pipe_x + 9):
		img.set_pixel(x, pipe_y + 2, Color(0.18, 0.18, 0.20))

func _draw_gothic_cross(img: Image, bw: int, bh: int) -> void:
	var cross_x := int(bw / 2)
	var cross_y := 4
	if cross_x < 2:
		return
	for y in range(cross_y, min(cross_y + 10, bh - 4)):
		img.set_pixel(cross_x, y, Color(0.85, 0.85, 0.85))
	for x in range(cross_x - 2, cross_x + 3):
		img.set_pixel(x, cross_y + 4, Color(0.85, 0.85, 0.85))

func _draw_rooftop_garden(img: Image, bw: int, bh: int) -> void:
	var garden_w := mini(12, bw - 10)
	var garden_h := 6
	var garden_x := 4
	var garden_y := 4
	for x in range(garden_x, garden_x + garden_w):
		for y in range(garden_y, garden_y + garden_h):
			img.set_pixel(x, y, Color(0.12, 0.35, 0.14))
	for x in range(garden_x, garden_x + garden_w, 3):
		img.set_pixel(x, garden_y + 2, Color(0.18, 0.42, 0.18))


func _create_decorations() -> void:
	match screen_type:
		OverworldGrid.ScreenType.PARK:
			_create_park_content()
		OverworldGrid.ScreenType.WATER:
			_create_water_content()
		OverworldGrid.ScreenType.DOCK:
			_create_dock_content()
		_:
			_create_street_decorations()


func _create_park_content() -> void:
	# Fill with grass using Polygon2D
	var grass := Polygon2D.new()
	grass.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(SCREEN_WIDTH, 0),
		Vector2(SCREEN_WIDTH, SCREEN_HEIGHT),
		Vector2(0, SCREEN_HEIGHT),
	])
	grass.color = Color(0.15, 0.4, 0.15)
	grass.z_index = -9
	add_child(grass)
	
	# Paths
	var path_v := Polygon2D.new()
	path_v.polygon = PackedVector2Array([
		Vector2(SCREEN_WIDTH / 2 - 16, 0),
		Vector2(SCREEN_WIDTH / 2 + 16, 0),
		Vector2(SCREEN_WIDTH / 2 + 16, SCREEN_HEIGHT),
		Vector2(SCREEN_WIDTH / 2 - 16, SCREEN_HEIGHT),
	])
	path_v.color = Color(0.5, 0.45, 0.3)
	path_v.z_index = -8
	add_child(path_v)
	
	var path_h := Polygon2D.new()
	path_h.polygon = PackedVector2Array([
		Vector2(0, SCREEN_HEIGHT / 2 - 12),
		Vector2(SCREEN_WIDTH, SCREEN_HEIGHT / 2 - 12),
		Vector2(SCREEN_WIDTH, SCREEN_HEIGHT / 2 + 12),
		Vector2(0, SCREEN_HEIGHT / 2 + 12),
	])
	path_h.color = Color(0.5, 0.45, 0.3)
	path_h.z_index = -8
	add_child(path_h)
	
	# Trees (collision circles)
	for i in range(20):
		var tx := rng.randi_range(48, SCREEN_WIDTH - 48)
		var ty := rng.randi_range(48, SCREEN_HEIGHT - 48)
		# Skip paths
		if abs(tx - SCREEN_WIDTH / 2) < 32 or abs(ty - SCREEN_HEIGHT / 2) < 24:
			continue
		_create_tree(tx, ty)


func _create_tree(tx: int, ty: int) -> void:
	var size := rng.randi_range(12, 20)
	# Use Polygon2D circle approximation for tree canopy
	var points := PackedVector2Array()
	var segments := 8
	for i in range(segments):
		var angle := TAU * i / segments
		points.append(Vector2(cos(angle) * size, sin(angle) * size))
	
	var canopy := Polygon2D.new()
	canopy.polygon = points
	canopy.color = Color(0.1, 0.35, 0.1)
	canopy.position = Vector2(tx, ty)
	canopy.z_index = -4
	add_child(canopy)
	
	# Tree trunk collision (small)
	var body := StaticBody2D.new()
	body.position = Vector2(tx, ty)
	body.collision_layer = 4
	add_child(body)
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 6.0
	col.shape = shape
	body.add_child(col)


func _create_water_content() -> void:
	# Water using Polygon2D
	var water := Polygon2D.new()
	water.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(SCREEN_WIDTH, 0),
		Vector2(SCREEN_WIDTH, SCREEN_HEIGHT),
		Vector2(0, SCREEN_HEIGHT),
	])
	water.color = Color(0.1, 0.18, 0.35)
	water.z_index = -9
	add_child(water)
	
	# Water is impassable — full screen collision
	var body := StaticBody2D.new()
	body.position = Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT * 0.5)
	body.collision_layer = 4
	add_child(body)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(SCREEN_WIDTH, SCREEN_HEIGHT)
	col.shape = shape
	body.add_child(col)


func _create_dock_content() -> void:
	# Dock planks on left half
	var dock := Polygon2D.new()
	dock.polygon = PackedVector2Array([
		Vector2(0, 0),
		Vector2(SCREEN_WIDTH / 2, 0),
		Vector2(SCREEN_WIDTH / 2, SCREEN_HEIGHT),
		Vector2(0, SCREEN_HEIGHT),
	])
	dock.color = Color(0.45, 0.32, 0.18)
	dock.z_index = -9
	add_child(dock)
	
	# Water on right half
	var water := Polygon2D.new()
	water.polygon = PackedVector2Array([
		Vector2(SCREEN_WIDTH / 2, 0),
		Vector2(SCREEN_WIDTH, 0),
		Vector2(SCREEN_WIDTH, SCREEN_HEIGHT),
		Vector2(SCREEN_WIDTH / 2, SCREEN_HEIGHT),
	])
	water.color = Color(0.1, 0.18, 0.35)
	water.z_index = -9
	add_child(water)
	
	# Water collision on right half
	var body := StaticBody2D.new()
	body.position = Vector2(SCREEN_WIDTH * 0.75, SCREEN_HEIGHT * 0.5)
	body.collision_layer = 4
	add_child(body)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT)
	col.shape = shape
	body.add_child(col)


func _create_street_decorations() -> void:
	# Streetlights along roads
	var road_y := SCREEN_HEIGHT / 2 - 24
	for x in range(64, SCREEN_WIDTH - 64, 160):
		_create_streetlight(x, road_y - 8)
		_create_streetlight(x + 80, road_y + 56)
	
	# Parked cars
	for i in range(rng.randi_range(3, 8)):
		var cx := rng.randi_range(64, SCREEN_WIDTH - 64)
		var cy_options := [road_y - 4, road_y + 52]
		var cy: int = cy_options[rng.randi() % 2]
		_create_parked_car(cx, cy)


func _create_streetlight(lx: int, ly: int) -> void:
	var img := Image.create(4, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.3, 0.3, 0.35))
	# Light at top
	for x in range(4):
		for y in range(4):
			img.set_pixel(x, y, Color(0.9, 0.85, 0.5))
	
	var tex := ImageTexture.create_from_image(img)
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = Vector2(lx, ly)
	sprite.z_index = -3
	add_child(sprite)


func _create_parked_car(cx: int, cy: int) -> void:
	var car_colors := [
		Color(0.3, 0.15, 0.15),
		Color(0.15, 0.15, 0.3),
		Color(0.2, 0.2, 0.2),
		Color(0.35, 0.3, 0.15),
	]
	var color: Color = car_colors[rng.randi() % car_colors.size()]
	var cw := rng.randi_range(24, 32)
	var ch := 14
	
	var img := Image.create(cw, ch, false, Image.FORMAT_RGBA8)
	img.fill(color)
	# Windshield
	for x in range(cw - 8, cw - 3):
		for y in range(3, ch - 3):
			if x < cw:
				img.set_pixel(x, y, Color(0.4, 0.5, 0.6))
	# Taillights
	img.set_pixel(0, 2, Color(0.9, 0.2, 0.1))
	img.set_pixel(0, ch - 3, Color(0.9, 0.2, 0.1))
	
	var tex := ImageTexture.create_from_image(img)
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = Vector2(cx, cy)
	sprite.z_index = -4
	add_child(sprite)
	
	# Car collision
	var body := StaticBody2D.new()
	body.position = Vector2(cx, cy)
	body.collision_layer = 4
	add_child(body)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(cw, ch)
	col.shape = shape
	body.add_child(col)


func _create_boundaries() -> void:
	# Screen-edge boundaries are handled by the overworld scene (only at world edges)
	pass


func create_edge_barricades(blocked_edges: Array) -> void:
	## Place barricades and stop signs on edges that don't lead to another screen.
	## blocked_edges is an array of strings: "top", "bottom", "left", "right"
	for edge in blocked_edges:
		match edge:
			"top":
				_place_barricade_row_h(0, true)
			"bottom":
				_place_barricade_row_h(SCREEN_HEIGHT - 20, false)
			"left":
				_place_barricade_row_v(0, true)
			"right":
				_place_barricade_row_v(SCREEN_WIDTH - 20, false)


func _place_barricade_row_h(y_pos: int, is_top: bool) -> void:
	## Place barricades along a horizontal edge with stop signs at intervals.
	var spacing := 200
	var barricade_y := y_pos + (4 if is_top else -4)
	
	# Place barricades across the full width
	for x in range(0, SCREEN_WIDTH, spacing):
		_create_barricade(Vector2(x + spacing * 0.5, barricade_y), true)
	
	# Place stop signs at road intersections
	var road_spacing := SCREEN_WIDTH / 4
	for i in range(1, 4):
		var sign_x := i * road_spacing
		_create_stop_sign(Vector2(sign_x, barricade_y))
	
	# Also place at screen edges where roads exit
	_create_stop_sign(Vector2(80, barricade_y))
	_create_stop_sign(Vector2(SCREEN_WIDTH - 80, barricade_y))
	
	# Collision wall to block player
	var wall := StaticBody2D.new()
	wall.name = "EdgeWall_top" if is_top else "EdgeWall_bottom"
	wall.position = Vector2(SCREEN_WIDTH * 0.5, barricade_y)
	wall.collision_layer = 4
	add_child(wall)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(SCREEN_WIDTH, 12.0)
	col.shape = shape
	wall.add_child(col)


func _place_barricade_row_v(x_pos: int, is_left: bool) -> void:
	## Place barricades along a vertical edge with stop signs at intervals.
	var spacing := 160
	var barricade_x := x_pos + (4 if is_left else -4)
	
	# Place barricades along the height
	for y in range(0, SCREEN_HEIGHT, spacing):
		_create_barricade(Vector2(barricade_x, y + spacing * 0.5), false)
	
	# Place stop signs at road intersections
	var road_y := SCREEN_HEIGHT / 2 - 24
	_create_stop_sign(Vector2(barricade_x, road_y))
	_create_stop_sign(Vector2(barricade_x, road_y + 48))
	
	# Collision wall to block player
	var wall := StaticBody2D.new()
	wall.name = "EdgeWall_left" if is_left else "EdgeWall_right"
	wall.position = Vector2(barricade_x, SCREEN_HEIGHT * 0.5)
	wall.collision_layer = 4
	add_child(wall)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12.0, SCREEN_HEIGHT)
	col.shape = shape
	wall.add_child(col)


func _create_barricade(pos: Vector2, horizontal: bool) -> void:
	## Draw a striped orange/white barricade.
	var bw := 48 if horizontal else 10
	var bh := 10 if horizontal else 48
	
	var img := Image.create(bw, bh, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.1, 0.1, 0.1))
	
	# Orange and white diagonal stripes
	for x in range(bw):
		for y in range(bh):
			var stripe := ((x + y) / 4) % 2
			if stripe == 0:
				img.set_pixel(x, y, Color(0.9, 0.5, 0.0))
			else:
				img.set_pixel(x, y, Color(0.9, 0.9, 0.9))
	
	# Dark border
	for x in range(bw):
		img.set_pixel(x, 0, Color(0.15, 0.15, 0.15))
		img.set_pixel(x, bh - 1, Color(0.15, 0.15, 0.15))
	for y in range(bh):
		img.set_pixel(0, y, Color(0.15, 0.15, 0.15))
		img.set_pixel(bw - 1, y, Color(0.15, 0.15, 0.15))
	
	var tex := ImageTexture.create_from_image(img)
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = pos
	sprite.z_index = 3
	add_child(sprite)


func _create_stop_sign(pos: Vector2) -> void:
	## Draw a pixel-art stop sign (post + octagonal sign).
	var sign_size := 14
	var post_height := 20
	var total_h := sign_size + post_height
	
	var img := Image.create(sign_size, total_h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	
	# Post (gray metal pole)
	var post_x := sign_size / 2
	for y in range(sign_size, total_h):
		if post_x - 1 >= 0:
			img.set_pixel(post_x - 1, y, Color(0.4, 0.4, 0.45))
		img.set_pixel(post_x, y, Color(0.5, 0.5, 0.55))
		if post_x + 1 < sign_size:
			img.set_pixel(post_x + 1, y, Color(0.4, 0.4, 0.45))
	
	# Octagonal stop sign (red with white border)
	var center := sign_size / 2
	var radius := sign_size / 2 - 1
	for x in range(sign_size):
		for y in range(sign_size):
			var dx := abs(x - center)
			var dy := abs(y - center)
			# Octagon approximation: diamond clipped to square
			if dx + dy <= radius + 2 and dx <= radius and dy <= radius:
				# White border (outer ring)
				if dx + dy >= radius or dx >= radius - 1 or dy >= radius - 1:
					img.set_pixel(x, y, Color(0.95, 0.95, 0.95))
				else:
					img.set_pixel(x, y, Color(0.85, 0.1, 0.1))
	
	# "STOP" text (simplified as white dots in center)
	var text_y := center - 1
	# S
	if center - 4 >= 0 and text_y >= 0 and text_y < sign_size:
		img.set_pixel(center - 4, text_y, Color(1.0, 1.0, 1.0))
	# T
	if center - 2 >= 0 and text_y >= 0 and text_y < sign_size:
		img.set_pixel(center - 2, text_y, Color(1.0, 1.0, 1.0))
	# O
	if center >= 0 and center < sign_size and text_y >= 0 and text_y < sign_size:
		img.set_pixel(center, text_y, Color(1.0, 1.0, 1.0))
	# P
	if center + 2 < sign_size and text_y >= 0 and text_y < sign_size:
		img.set_pixel(center + 2, text_y, Color(1.0, 1.0, 1.0))
	
	var tex := ImageTexture.create_from_image(img)
	var sprite := Sprite2D.new()
	sprite.texture = tex
	sprite.position = pos
	sprite.z_index = 4
	add_child(sprite)


func _get_ground_color() -> Color:
	match screen_type:
		OverworldGrid.ScreenType.RESIDENTIAL:
			return Color(0.48, 0.45, 0.42)
		OverworldGrid.ScreenType.COMMERCIAL:
			return Color(0.42, 0.4, 0.38)
		OverworldGrid.ScreenType.INDUSTRIAL:
			return Color(0.35, 0.33, 0.32)
		OverworldGrid.ScreenType.PARK:
			return Color(0.2, 0.45, 0.2)
		OverworldGrid.ScreenType.WATER:
			return Color(0.1, 0.18, 0.35)
		OverworldGrid.ScreenType.DOCK:
			return Color(0.4, 0.35, 0.25)
		OverworldGrid.ScreenType.CATHEDRAL:
			return Color(0.4, 0.38, 0.45)
		OverworldGrid.ScreenType.SEWER_DISTRICT:
			return Color(0.3, 0.32, 0.28)
		_:
			return Color(0.4, 0.4, 0.4)
