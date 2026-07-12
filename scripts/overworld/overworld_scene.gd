extends Node2D
## Overworld scene root. Manages screen-based navigation (Zelda II style).
## The overworld is an 8×6 grid of large screens (2560×480px each).
## Camera is locked to the current screen. Transitions slide to adjacent screens.

signal screen_changed(new_col: int, new_row: int)

@onready var player: CharacterBody2D = $PlayerOverworld
@onready var camera: Camera2D = $PlayerOverworld/Camera2D

var grid: OverworldGrid
var current_screen := Vector2i(0, 0)  # Start at Central Park
var active_screen_node: Node2D = null
var is_transitioning := false

const SCREEN_WIDTH := 2560
const SCREEN_HEIGHT := 480
const EDGE_MARGIN := 4  # Pixels from edge to trigger transition

# Preload NPC scripts so the class hierarchy (NPCBase → ShopkeeperNPC → ProceduralNPC)
# is resolved at parse time. Using load() at runtime causes "Could not resolve class" errors.
const NPCBaseScript = preload("res://scripts/npc/npc_base.gd")
const ShopInventoryEntryScript = preload("res://scripts/npc/shop_inventory_entry.gd")
const ShopkeeperNPCScript = preload("res://scripts/npc/shopkeeper_npc.gd")
const ProceduralNPCScript = preload("res://scripts/npc/procedural_npc.gd")

## Theme palette identifier resolved from the active RegionDescriptor.
## Falls back to "city_neutral" when no manager is primed.
var theme_palette: String = "city_neutral"

# Bandit invasion threat indicator nodes (keyed by "col_row")
var _threat_indicators: Dictionary = {}


func _ready() -> void:
	# --- Region descriptor resolution ---
	# If OverworldRegionManager is primed with a descriptor, use its dimensions
	# and theme. Otherwise fall back to the hardcoded city_center values (8×6).
	var grid_width := 8
	var grid_height := 6

	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and region_mgr.get("current_descriptor"):
		var desc = region_mgr.current_descriptor
		grid_width = desc.width
		grid_height = desc.height
		theme_palette = desc.theme_palette
	else:
		# Legacy / editor-play fallback — city_center defaults
		grid_width = 8
		grid_height = 6
		theme_palette = "city_neutral"

	grid = OverworldGrid.create_with_size(grid_width, grid_height)
	_setup_grid_layout()
	
	# Setup player
	_setup_player_collision()
	_setup_player_sprite()
	
	# Place player in center of starting screen
	var start_world := grid.screen_to_world(current_screen.x, current_screen.y)
	player.position = start_world + Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT * 0.5)
	
	# Setup camera for screen-locking
	_setup_camera()
	
	# Initialize bandit invasion system with POI positions
	_initialize_bandit_invasion()
	BanditInvasion.threat_changed.connect(_on_threat_changed)
	
	# Add sabbatical system
	var sabbatical := CharlieSabbatical.new()
	sabbatical.name = "CharlieSabbatical"
	sabbatical.add_to_group("sabbatical")
	add_child(sabbatical)
	
	# Spawn dog companion BEFORE loading save so _apply_dog_data can find it
	_spawn_dog_if_adopted()
	
	# Check if we're returning from an encounter (save position before load_game overwrites it)
	var encounter_return_pos := Vector2.ZERO
	var encounter_return_cell := Vector2i(-1, -1)
	var returning_from_encounter := GameManager.has_meta("returning_from_encounter")
	if returning_from_encounter:
		if GameManager.has_meta("saved_overworld_position"):
			encounter_return_pos = GameManager.get_meta("saved_overworld_position")
		if GameManager.has_meta("saved_overworld_cell"):
			encounter_return_cell = GameManager.get_meta("saved_overworld_cell")
		GameManager.remove_meta("returning_from_encounter")
	
	# Load saved game state — but only on a true cold-start. If GameManager has
	# already captured live player state from a previous scene, that snapshot
	# was applied to the new PlayerStats node when it entered the tree. Loading
	# from disk here would clobber items/cash/XP picked up during the level.
	var has_session_state := GameManager.has_meta(GameManager.PLAYER_STATE_META)
	if not has_session_state:
		SaveManager.load_game()
	
	# Apply position: encounter return takes priority over save file
	if returning_from_encounter and encounter_return_pos != Vector2.ZERO:
		player.position = encounter_return_pos
		if encounter_return_cell != Vector2i(-1, -1):
			current_screen = encounter_return_cell
	elif GameManager.has_meta("saved_overworld_position"):
		var saved_pos: Vector2 = GameManager.get_meta("saved_overworld_position")
		if saved_pos != Vector2.ZERO:
			player.position = saved_pos
		if GameManager.has_meta("saved_overworld_cell"):
			var saved_cell: Vector2i = GameManager.get_meta("saved_overworld_cell")
			if saved_cell != current_screen:
				current_screen = saved_cell

	# Check if region_mgr set an entry anchor
	var entry_anchor := ""
	if region_mgr and region_mgr.has_meta("entry_anchor"):
		entry_anchor = region_mgr.get_meta("entry_anchor")
		region_mgr.remove_meta("entry_anchor")

	if not entry_anchor.is_empty():
		var region_id := "city_center"
		if region_mgr and region_mgr.get("current_region_id"):
			region_id = region_mgr.current_region_id
		
		match region_id:
			"city_center":
				match entry_anchor:
					"city_junkyard":
						current_screen = Vector2i(0, 4)
						player.position = grid.screen_to_world(0, 4) + Vector2(24, SCREEN_HEIGHT / 2)
					"city_shipyard":
						current_screen = Vector2i(7, 4)
						player.position = grid.screen_to_world(7, 4) + Vector2(SCREEN_WIDTH - 24, SCREEN_HEIGHT / 2)
					"random_city_entrance":
						var last_cell: Vector2i = GameManager.get_meta("last_city_exit_screen") if GameManager.has_meta("last_city_exit_screen") else Vector2i(0, 2)
						current_screen = last_cell
						if last_cell == Vector2i(0, 2):
							player.position = grid.screen_to_world(0, 2) + Vector2(24, SCREEN_HEIGHT / 2)
						else:
							player.position = grid.screen_to_world(4, 5) + Vector2(SCREEN_WIDTH / 2, SCREEN_HEIGHT - 24)
			"broken_ski_slope":
				match entry_anchor:
					"slope_base":
						current_screen = Vector2i(0, 2)
						player.position = grid.screen_to_world(0, 2) + Vector2(24, SCREEN_HEIGHT / 2)
					"summit_lifthouse":
						current_screen = Vector2i(2, 0)
						player.position = grid.screen_to_world(2, 0) + Vector2(SCREEN_WIDTH / 2, 24)
			"drive_in_theater":
				match entry_anchor:
					"lot_perimeter":
						current_screen = Vector2i(1, 0)
						player.position = grid.screen_to_world(1, 0) + Vector2(24, SCREEN_HEIGHT / 2)
					"screen_tower":
						current_screen = Vector2i(0, 1)
						player.position = grid.screen_to_world(0, 1) + Vector2(SCREEN_WIDTH / 2, SCREEN_HEIGHT - 24)
			"wasteland":
				match entry_anchor:
					"wasteland_border":
						var last_cell: Vector2i = GameManager.get_meta("last_wasteland_entry_screen") if GameManager.has_meta("last_wasteland_entry_screen") else Vector2i(0, 2)
						current_screen = last_cell
						if last_cell == Vector2i(0, 2):
							player.position = grid.screen_to_world(0, 2) + Vector2(24, SCREEN_HEIGHT / 2)
						else:
							current_screen = Vector2i(0, 0)
							player.position = grid.screen_to_world(0, 0) + Vector2(24, SCREEN_HEIGHT / 2)
					"wasteland_canyon":
						var last_cell: Vector2i = GameManager.get_meta("last_wasteland_exit_screen") if GameManager.has_meta("last_wasteland_exit_screen") else Vector2i(3, 1)
						current_screen = last_cell
						player.position = grid.screen_to_world(last_cell.x, last_cell.y) + Vector2(SCREEN_WIDTH - 24, SCREEN_HEIGHT / 2)
			"dilapidated_city":
				match entry_anchor:
					"city_outskirts":
						current_screen = Vector2i(0, 1)
						player.position = grid.screen_to_world(0, 1) + Vector2(24, SCREEN_HEIGHT / 2)
	
	# Ensure player is within the current screen bounds (prevents grey screen)
	var screen_origin := grid.screen_to_world(current_screen.x, current_screen.y)
	var local_pos := player.position - screen_origin
	if local_pos.x < 0 or local_pos.x > SCREEN_WIDTH or local_pos.y < 0 or local_pos.y > SCREEN_HEIGHT:
		player.position = screen_origin + Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT * 0.5)
	
	# Update camera limits for the final screen position
	_update_camera_limits(current_screen)
	
	# Load the initial screen content immediately so the first frame has visuals
	_load_screen(current_screen.x, current_screen.y)
	
	# Spawn a Cadillac near the player's starting position (deferred to avoid blocking _ready)
	call_deferred("_spawn_cadillac")


func _physics_process(_delta: float) -> void:
	if is_transitioning:
		return
	_check_screen_edge()
	_update_threat_indicators()
	_check_poi_interaction()


func _check_screen_edge() -> void:
	# Use the vehicle position if the player is driving, otherwise use player position
	var check_node: Node2D = player
	var active_vehicle: Node2D = _get_active_vehicle()
	if active_vehicle:
		check_node = active_vehicle

	var screen_origin := grid.screen_to_world(current_screen.x, current_screen.y)
	var local_pos := check_node.position - screen_origin
	
	var new_screen := current_screen
	var edge_crossed := false
	var edge_direction := ""
	
	# Check right edge
	if local_pos.x >= SCREEN_WIDTH - EDGE_MARGIN:
		edge_direction = "east"
		if grid.is_valid_screen(current_screen.x + 1, current_screen.y):
			new_screen = Vector2i(current_screen.x + 1, current_screen.y)
			edge_crossed = true
	# Check left edge
	elif local_pos.x <= EDGE_MARGIN:
		edge_direction = "west"
		if grid.is_valid_screen(current_screen.x - 1, current_screen.y):
			new_screen = Vector2i(current_screen.x - 1, current_screen.y)
			edge_crossed = true
	# Check bottom edge
	elif local_pos.y >= SCREEN_HEIGHT - EDGE_MARGIN:
		edge_direction = "south"
		if grid.is_valid_screen(current_screen.x, current_screen.y + 1):
			new_screen = Vector2i(current_screen.x, current_screen.y + 1)
			edge_crossed = true
	# Check top edge
	elif local_pos.y <= EDGE_MARGIN:
		edge_direction = "north"
		if grid.is_valid_screen(current_screen.x, current_screen.y - 1):
			new_screen = Vector2i(current_screen.x, current_screen.y - 1)
			edge_crossed = true

	# Check for linear and alternative leg pathway transition crossings
	var region_id := "city_center"
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and region_mgr.get("current_region_id"):
		region_id = region_mgr.current_region_id

	if (edge_crossed or edge_direction != ""):
		var leg_id := ""
		var inbound_dir := ""
		
		if region_id == "city_center":
			if current_screen == Vector2i(0, 4) and edge_direction == "west":
				leg_id = "mountain_road"
				inbound_dir = "west"
			elif current_screen == Vector2i(7, 4) and edge_direction == "east":
				leg_id = "country_road"
				inbound_dir = "west"
			elif current_screen == Vector2i(0, 2) and edge_direction == "west":
				GameManager.set_meta("last_city_exit_screen", Vector2i(0, 2))
				GameManager.set_meta("last_wasteland_entry_screen", Vector2i(0, 2))
				leg_id = "city_wasteland_pass"
				inbound_dir = "west"
			elif current_screen == Vector2i(4, 5) and edge_direction == "south":
				GameManager.set_meta("last_city_exit_screen", Vector2i(4, 5))
				GameManager.set_meta("last_wasteland_entry_screen", Vector2i(0, 0))
				leg_id = "city_wasteland_pass"
				inbound_dir = "west"
		elif region_id == "broken_ski_slope":
			if current_screen == Vector2i(0, 2) and edge_direction == "west":
				leg_id = "mountain_road"
				inbound_dir = "east"
			elif current_screen == Vector2i(2, 0) and edge_direction == "north":
				leg_id = "lift_cable"
				inbound_dir = "north"
		elif region_id == "drive_in_theater":
			if current_screen == Vector2i(1, 0) and edge_direction == "west":
				leg_id = "country_road"
				inbound_dir = "east"
			elif current_screen == Vector2i(0, 1) and edge_direction == "south":
				leg_id = "lift_cable"
				inbound_dir = "south"
		elif region_id == "wasteland":
			if current_screen == Vector2i(0, 2) and edge_direction == "west":
				GameManager.set_meta("last_city_exit_screen", Vector2i(0, 2))
				leg_id = "city_wasteland_pass"
				inbound_dir = "east"
			elif current_screen == Vector2i(0, 0) and edge_direction == "west":
				GameManager.set_meta("last_city_exit_screen", Vector2i(4, 5))
				leg_id = "city_wasteland_pass"
				inbound_dir = "east"
			elif current_screen == Vector2i(3, 1) and edge_direction == "east":
				GameManager.set_meta("last_wasteland_exit_screen", Vector2i(3, 1))
				leg_id = "wasteland_boss_pass"
				inbound_dir = "west"
			elif current_screen == Vector2i(3, 2) and edge_direction == "east":
				GameManager.set_meta("last_wasteland_exit_screen", Vector2i(3, 2))
				leg_id = "wasteland_boss_pass"
				inbound_dir = "west"
		elif region_id == "dilapidated_city":
			if current_screen == Vector2i(0, 1) and edge_direction == "west":
				leg_id = "wasteland_boss_pass"
				inbound_dir = "east"

		if not leg_id.is_empty():
			# Save positions
			GameManager.set_meta("saved_overworld_position", check_node.position)
			GameManager.set_meta("saved_overworld_cell", current_screen)
			var leg_mgr = get_node_or_null("/root/LegManager")
			if leg_mgr:
				var success = leg_mgr.enter_leg(leg_id, inbound_dir)
				if not success:
					# Push back slightly to prevent collision loop
					if edge_direction == "west":
						check_node.position.x += 16
					elif edge_direction == "east":
						check_node.position.x -= 16
					elif edge_direction == "north":
						check_node.position.y += 16
					elif edge_direction == "south":
						check_node.position.y -= 16
			return
	
	if edge_crossed and new_screen != current_screen:
		if not grid.is_screen_locked(new_screen.x, new_screen.y):
			_transition_to_screen(new_screen)


func _transition_to_screen(new_screen: Vector2i) -> void:
	is_transitioning = true
	
	# Lock player input during transition
	if player.has_method("lock_input"):
		player.lock_input()
	
	var old_screen := current_screen
	current_screen = new_screen
	
	# Calculate direction of transition
	var dir := Vector2i(new_screen.x - old_screen.x, new_screen.y - old_screen.y)
	
	# Determine which node to reposition (vehicle if driving, player if walking)
	var active_vehicle: Node2D = _get_active_vehicle()
	var move_node: Node2D = active_vehicle if active_vehicle else player
	
	# Move to opposite edge of new screen
	var new_origin := grid.screen_to_world(new_screen.x, new_screen.y)
	var node_local := move_node.position - grid.screen_to_world(old_screen.x, old_screen.y)
	
	if dir.x > 0:  # Moving right
		move_node.position = new_origin + Vector2(EDGE_MARGIN + 8, node_local.y)
	elif dir.x < 0:  # Moving left
		move_node.position = new_origin + Vector2(SCREEN_WIDTH - EDGE_MARGIN - 8, node_local.y)
	elif dir.y > 0:  # Moving down
		move_node.position = new_origin + Vector2(node_local.x, EDGE_MARGIN + 8)
	elif dir.y < 0:  # Moving up
		move_node.position = new_origin + Vector2(node_local.x, SCREEN_HEIGHT - EDGE_MARGIN - 8)
	
	# Keep the player position synced with the vehicle
	if active_vehicle:
		player.position = active_vehicle.position
	
	# Load new screen content
	_load_screen(new_screen.x, new_screen.y)
	
	# Update camera limits for new screen
	_update_camera_limits(new_screen)
	
	# Brief pause for the transition feel, then unlock
	var tween := create_tween()
	tween.tween_interval(GameConfig.OVERWORLD_TRANSITION_SPEED)
	tween.tween_callback(_on_transition_complete)
	
	screen_changed.emit(new_screen.x, new_screen.y)


func _on_transition_complete() -> void:
	is_transitioning = false
	if player.has_method("unlock_input"):
		player.unlock_input()


func _get_active_vehicle() -> Node2D:
	## Returns the vehicle the player is currently driving, or null if walking.
	var vehicles := get_tree().get_nodes_in_group("vehicles")
	for v: Node in vehicles:
		if v is VehicleBase and v.is_occupied:
			return v
	# Also check by class directly in case not in group
	for child: Node in get_children():
		if child is VehicleBase and child.is_occupied:
			return child
	return null


func _unload_screen() -> void:
	if active_screen_node:
		if active_screen_node.get_parent() and active_screen_node.get_parent().name == "ScreenGrid":
			active_screen_node.visible = false
		else:
			active_screen_node.queue_free()
		active_screen_node = null


func _load_screen(col: int, row: int) -> void:
	_unload_screen()
	
	# Clear old threat indicators
	_threat_indicators.clear()
	
	# Check if custom screen node exists under ScreenGrid
	var custom_screen: Node2D = null
	if has_node("ScreenGrid"):
		var grid_node = get_node("ScreenGrid")
		var node_name := "Screen_%d_%d" % [col, row]
		if grid_node.has_node(node_name):
			custom_screen = grid_node.get_node(node_name)
	
	if custom_screen:
		custom_screen.position = grid.screen_to_world(col, row)
		custom_screen.visible = true
		active_screen_node = custom_screen
		_play_screen_music(col, row)
		return
	
	# Create a simple container node for screen content procedurally
	var screen_container := Node2D.new()
	screen_container.name = "Screen_%d_%d" % [col, row]
	screen_container.position = grid.screen_to_world(col, row)
	add_child(screen_container)
	
	# Load background image for this screen type
	var screen_type := grid.get_screen_type(col, row)
	if screen_type < 0:
		screen_type = OverworldGrid.ScreenType.RESIDENTIAL
	
	var bg_path := _get_overworld_bg_path(screen_type)
	var bg_tex: Texture2D = null
	if ResourceLoader.exists(bg_path):
		bg_tex = load(bg_path) as Texture2D
	
	if bg_tex:
		var bg_sprite := Sprite2D.new()
		bg_sprite.texture = bg_tex
		bg_sprite.centered = false
		bg_sprite.position = Vector2.ZERO
		# Scale the background to fill the full screen area (2560x480)
		var scale_x := float(SCREEN_WIDTH) / bg_tex.get_width()
		var scale_y := float(SCREEN_HEIGHT) / bg_tex.get_height()
		bg_sprite.scale = Vector2(scale_x, scale_y)
		bg_sprite.z_index = -10
		screen_container.add_child(bg_sprite)
	else:
		# Fallback: solid color ground
		var ground_color := _get_screen_ground_color(screen_type)
		var ground_img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
		ground_img.fill(ground_color)
		var ground_tex := ImageTexture.create_from_image(ground_img)
		var ground_sprite := Sprite2D.new()
		ground_sprite.texture = ground_tex
		ground_sprite.centered = false
		ground_sprite.position = Vector2.ZERO
		ground_sprite.scale = Vector2(SCREEN_WIDTH / 4.0, SCREEN_HEIGHT / 4.0)
		ground_sprite.z_index = -10
		screen_container.add_child(ground_sprite)
	
	# Create building collision boxes (invisible walls for buildings in the background)
	if screen_type != OverworldGrid.ScreenType.WATER and screen_type != OverworldGrid.ScreenType.PARK:
		if screen_type == OverworldGrid.ScreenType.WASTELAND:
			_create_wasteland_obstacles(screen_container)
		elif screen_type == OverworldGrid.ScreenType.RUINS:
			_create_ruins_obstacles(screen_container)
		else:
			_create_simple_buildings(screen_container)
	
	# Draw roads/paths on every walkable screen (skip pure water)
	if screen_type != OverworldGrid.ScreenType.WATER:
		_create_simple_roads(screen_container, screen_type)
	
	# Add POIs for this screen
	_spawn_pois(screen_container, col, row)
	
	# Spawn NPCs for this screen
	_spawn_npcs(screen_container, col, row)
	
	# Spawn overworld items for this screen (hash-distributed across all screens)
	_spawn_overworld_items(screen_container, col, row)
	
	# Spawn overworld abilities for this screen (hash-distributed across all screens)
	_spawn_overworld_abilities(screen_container, col, row)
	
	# Spawn overworld defensive items for this screen (hash-distributed across all screens)
	_spawn_defensive_items(screen_container, col, row)
	
	# Spawn overworld weapons for this screen (hash-distributed across all screens)
	_spawn_overworld_weapons(screen_container, col, row)
	
	# Place barricades on edges that don't lead anywhere
	var blocked_edges := _get_blocked_edges(col, row)
	if blocked_edges.size() > 0:
		_create_simple_barricades(screen_container, blocked_edges)
	
	active_screen_node = screen_container
	
	# Play music based on screen type
	_play_screen_music(col, row)


func _create_simple_roads(parent: Node2D, screen_type: int) -> void:
	## Create roads using lightweight Polygon2D nodes.
	## Park screens get narrower, lighter "gravel paths" instead of asphalt streets.
	## Wasteland screens get cracked dirt tracks. Ruins get broken rubble-strewn roads.
	var is_park := screen_type == OverworldGrid.ScreenType.PARK
	var is_wasteland := screen_type == OverworldGrid.ScreenType.WASTELAND
	var is_ruins := screen_type == OverworldGrid.ScreenType.RUINS
	
	var road_color: Color
	var line_color: Color
	var road_h: int
	
	if is_park:
		road_color = Color(0.55, 0.46, 0.32)
		line_color = Color(0.7, 0.62, 0.4)
		road_h = 24
	elif is_wasteland:
		road_color = Color(0.5, 0.38, 0.2)  # Dusty dirt track
		line_color = Color(0.6, 0.5, 0.3)   # Faded tire marks
		road_h = 32
	elif is_ruins:
		road_color = Color(0.2, 0.18, 0.16)  # Cracked dark asphalt
		line_color = Color(0.35, 0.3, 0.25)  # Faded paint
		road_h = 40
	else:
		road_color = Color(0.22, 0.22, 0.25)
		line_color = Color(0.8, 0.75, 0.2)
		road_h = 48
	
	var road_y := SCREEN_HEIGHT / 2 - road_h / 2
	
	var h_road := Polygon2D.new()
	h_road.polygon = PackedVector2Array([
		Vector2(0, road_y), Vector2(SCREEN_WIDTH, road_y),
		Vector2(SCREEN_WIDTH, road_y + road_h), Vector2(0, road_y + road_h)
	])
	h_road.color = road_color
	h_road.z_index = -8
	parent.add_child(h_road)
	
	# Park paths get no centerline; wasteland gets dashed tire tracks; ruins get broken lines
	if not is_park and not is_wasteland:
		var h_line := Polygon2D.new()
		var cy := road_y + road_h / 2
		h_line.polygon = PackedVector2Array([
			Vector2(0, cy), Vector2(SCREEN_WIDTH, cy),
			Vector2(SCREEN_WIDTH, cy + 2), Vector2(0, cy + 2)
		])
		h_line.color = line_color
		h_line.z_index = -7
		parent.add_child(h_line)
	
	# Vertical roads at intervals (wasteland has fewer, ruins have broken ones)
	var road_spacing := SCREEN_WIDTH / 4
	var v_width: int
	if is_park:
		v_width = 24
	elif is_wasteland:
		v_width = 20
	elif is_ruins:
		v_width = 36
	else:
		v_width = 48
	
	var v_road_count := 3 if not is_wasteland else 1  # Wasteland has sparse paths
	for i in range(1, v_road_count + 1):
		var road_x: int
		if is_wasteland:
			road_x = SCREEN_WIDTH / 2 - v_width / 2  # Single central track
		else:
			road_x = i * road_spacing - v_width / 2
		var v_road := Polygon2D.new()
		v_road.polygon = PackedVector2Array([
			Vector2(road_x, 0), Vector2(road_x + v_width, 0),
			Vector2(road_x + v_width, SCREEN_HEIGHT), Vector2(road_x, SCREEN_HEIGHT)
		])
		v_road.color = road_color
		v_road.z_index = -8
		parent.add_child(v_road)
		
		# Center line — skipped on park and wasteland paths
		if is_park or is_wasteland:
			continue
		var cx := road_x + v_width / 2
		var v_line := Polygon2D.new()
		v_line.polygon = PackedVector2Array([
			Vector2(cx, 0), Vector2(cx + 2, 0),
			Vector2(cx + 2, SCREEN_HEIGHT), Vector2(cx, SCREEN_HEIGHT)
		])
		v_line.color = line_color
		v_line.z_index = -7
		parent.add_child(v_line)


func _create_simple_buildings(parent: Node2D) -> void:
	## Create buildings as simple colored rectangles with collision.
	var road_y := SCREEN_HEIGHT / 2 - 24
	var road_spacing := SCREEN_WIDTH / 4
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(parent.name)
	
	var building_colors := [
		Color(0.55, 0.23, 0.23),
		Color(0.42, 0.26, 0.15),
		Color(0.35, 0.35, 0.42),
		Color(0.3, 0.2, 0.2),
	]
	
	# Place buildings in blocks between roads (top and bottom of horizontal road)
	for row_idx in range(2):
		var start_y := 8 if row_idx == 0 else road_y + 56
		var max_h := (road_y - 16) if row_idx == 0 else (SCREEN_HEIGHT - road_y - 64)
		if max_h < 24:
			continue
		
		var x := 16
		while x < SCREEN_WIDTH - 48:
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
			
			var bw := rng.randi_range(32, 64)
			var bh := rng.randi_range(24, mini(max_h - 4, 80))
			if x + bw > SCREEN_WIDTH - 16:
				break
			
			var color: Color = building_colors[rng.randi() % building_colors.size()]
			
			# Building as Polygon2D
			var building := Polygon2D.new()
			building.polygon = PackedVector2Array([
				Vector2(x, start_y), Vector2(x + bw, start_y),
				Vector2(x + bw, start_y + bh), Vector2(x, start_y + bh)
			])
			building.color = color
			building.z_index = -5
			parent.add_child(building)
			
			# Collision
			var body := StaticBody2D.new()
			body.position = Vector2(x + bw * 0.5, start_y + bh * 0.5)
			body.collision_layer = 4
			parent.add_child(body)
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(bw, bh)
			col.shape = shape
			body.add_child(col)
			
			x += bw + rng.randi_range(8, 16)


func _create_wasteland_obstacles(parent: Node2D) -> void:
	## Create scattered wrecked vehicles, rock formations, and scrap piles for the wasteland.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(parent.name + "_wasteland")
	
	var obstacle_colors := [
		Color(0.45, 0.3, 0.15),   # Rusted metal
		Color(0.55, 0.4, 0.2),    # Sandstone rock
		Color(0.3, 0.25, 0.15),   # Dark scrap
		Color(0.6, 0.35, 0.1),    # Burned vehicle
	]
	
	var road_y := SCREEN_HEIGHT / 2 - 16
	var count := rng.randi_range(6, 12)
	
	for _i in range(count):
		var x := rng.randf_range(40.0, float(SCREEN_WIDTH) - 80.0)
		var y := rng.randf_range(20.0, float(SCREEN_HEIGHT) - 40.0)
		
		# Skip if on the road
		if y >= float(road_y - 10) and y <= float(road_y + 42):
			continue
		
		var bw := rng.randi_range(20, 48)
		var bh := rng.randi_range(16, 32)
		var color: Color = obstacle_colors[rng.randi() % obstacle_colors.size()]
		
		var obstacle := Polygon2D.new()
		obstacle.polygon = PackedVector2Array([
			Vector2(x, y), Vector2(x + bw, y),
			Vector2(x + bw, y + bh), Vector2(x, y + bh)
		])
		obstacle.color = color
		obstacle.z_index = -5
		parent.add_child(obstacle)
		
		# Collision
		var body := StaticBody2D.new()
		body.position = Vector2(x + bw * 0.5, y + bh * 0.5)
		body.collision_layer = 4
		parent.add_child(body)
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(bw, bh)
		col.shape = shape
		body.add_child(col)


func _create_ruins_obstacles(parent: Node2D) -> void:
	## Create crumbled building husks, rubble piles, and collapsed walls for the ruined city.
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(parent.name + "_ruins")
	
	var ruin_colors := [
		Color(0.2, 0.18, 0.15),   # Charred concrete
		Color(0.3, 0.25, 0.2),    # Crumbled brick
		Color(0.15, 0.12, 0.1),   # Dark debris
		Color(0.25, 0.2, 0.18),   # Collapsed wall
		Color(0.35, 0.28, 0.22),  # Exposed rebar
	]
	
	var road_y := SCREEN_HEIGHT / 2 - 20
	
	# Create large ruined building shells
	for row_idx in range(2):
		var start_y: float = 8.0 if row_idx == 0 else float(road_y + 60)
		var max_h: float = float(road_y - 20) if row_idx == 0 else float(SCREEN_HEIGHT - road_y - 68)
		if max_h < 24.0:
			continue
		
		var x := 16.0
		while x < float(SCREEN_WIDTH) - 48.0:
			# Skip the central road path
			var center_x := float(SCREEN_WIDTH) / 2.0
			if x + 32.0 > center_x - 30.0 and x < center_x + 30.0:
				x = center_x + 40.0
				continue
			
			var bw := float(rng.randi_range(40, 80))
			var bh := float(rng.randi_range(30, mini(int(max_h) - 4, 90)))
			if x + bw > float(SCREEN_WIDTH) - 16.0:
				break
			
			var color: Color = ruin_colors[rng.randi() % ruin_colors.size()]
			
			# Ruined building — irregular top edge to suggest collapse
			var building := Polygon2D.new()
			var jagged_top_offset := float(rng.randi_range(0, 12))
			building.polygon = PackedVector2Array([
				Vector2(x, start_y + jagged_top_offset),
				Vector2(x + bw * 0.3, start_y),
				Vector2(x + bw * 0.7, start_y + float(rng.randi_range(0, 8))),
				Vector2(x + bw, start_y + jagged_top_offset * 0.5),
				Vector2(x + bw, start_y + bh),
				Vector2(x, start_y + bh)
			])
			building.color = color
			building.z_index = -5
			parent.add_child(building)
			
			# Collision
			var body := StaticBody2D.new()
			body.position = Vector2(x + bw * 0.5, start_y + bh * 0.5)
			body.collision_layer = 4
			parent.add_child(body)
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(bw, bh)
			col.shape = shape
			body.add_child(col)
			
			x += bw + float(rng.randi_range(12, 24))


func _create_simple_barricades(parent: Node2D, blocked_edges: Array) -> void:
	## Place barricades on blocked edges using sprite + collision wall.
	var barricade_tex_path := "res://Assets/POI/poi_barricade.png"
	var barricade_tex: Texture2D = null
	if ResourceLoader.exists(barricade_tex_path):
		barricade_tex = load(barricade_tex_path) as Texture2D
	
	for edge in blocked_edges:
		var wall := StaticBody2D.new()
		wall.collision_layer = 4
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		
		match edge:
			"top":
				wall.position = Vector2(SCREEN_WIDTH * 0.5, 6)
				shape.size = Vector2(SCREEN_WIDTH, 12)
				_place_barricade_sprites(parent, barricade_tex, Vector2(0, 0), Vector2(SCREEN_WIDTH, 10), false)
			"bottom":
				wall.position = Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT - 6)
				shape.size = Vector2(SCREEN_WIDTH, 12)
				_place_barricade_sprites(parent, barricade_tex, Vector2(0, SCREEN_HEIGHT - 10), Vector2(SCREEN_WIDTH, 10), false)
			"left":
				wall.position = Vector2(6, SCREEN_HEIGHT * 0.5)
				shape.size = Vector2(12, SCREEN_HEIGHT)
				_place_barricade_sprites(parent, barricade_tex, Vector2(0, 0), Vector2(10, SCREEN_HEIGHT), true)
			"right":
				wall.position = Vector2(SCREEN_WIDTH - 6, SCREEN_HEIGHT * 0.5)
				shape.size = Vector2(12, SCREEN_HEIGHT)
				_place_barricade_sprites(parent, barricade_tex, Vector2(SCREEN_WIDTH - 10, 0), Vector2(10, SCREEN_HEIGHT), true)
		
		col.shape = shape
		wall.add_child(col)
		parent.add_child(wall)


func _place_barricade_sprites(parent: Node2D, tex: Texture2D, start: Vector2, size: Vector2, vertical: bool) -> void:
	## Tile barricade sprites along an edge, or fall back to a polygon.
	if tex:
		# Tile the barricade texture along the edge
		var tex_w := tex.get_width()
		var tex_h := tex.get_height()
		if vertical:
			var step := tex_h
			var y := start.y
			while y < start.y + size.y:
				var s := Sprite2D.new()
				s.texture = tex
				s.rotation = PI / 2.0
				s.centered = false
				s.position = Vector2(start.x + size.x, y)
				s.z_index = 3
				parent.add_child(s)
				y += step
		else:
			var step := tex_w
			var x := start.x
			while x < start.x + size.x:
				var s := Sprite2D.new()
				s.texture = tex
				s.centered = false
				s.position = Vector2(x, start.y)
				s.z_index = 3
				parent.add_child(s)
				x += step
	else:
		# Fallback polygon
		var bar := Polygon2D.new()
		bar.polygon = PackedVector2Array([
			start,
			start + Vector2(size.x, 0),
			start + size,
			start + Vector2(0, size.y)
		])
		bar.color = Color(0.9, 0.5, 0.0)
		bar.z_index = 3
		parent.add_child(bar)


func _play_screen_music(_col: int, _row: int) -> void:
	# Music is handled by the AudioManager playlist system.
	# It loops through all gameplay tracks automatically.
	pass


func _get_screen_ground_color(screen_type: int) -> Color:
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
		OverworldGrid.ScreenType.WASTELAND:
			return Color(0.6, 0.45, 0.25)  # Sandy orange-brown desert
		OverworldGrid.ScreenType.RUINS:
			return Color(0.25, 0.22, 0.2)  # Dark charred concrete
		_:
			return Color(0.4, 0.4, 0.4)


func _get_overworld_bg_path(screen_type: int) -> String:
	match screen_type:
		OverworldGrid.ScreenType.RESIDENTIAL:
			return "res://Assets/OverworldBackgrounds/overworld_residential.png"
		OverworldGrid.ScreenType.COMMERCIAL:
			return "res://Assets/OverworldBackgrounds/overworld_commercial.png"
		OverworldGrid.ScreenType.INDUSTRIAL:
			return "res://Assets/OverworldBackgrounds/overworld_industrial.png"
		OverworldGrid.ScreenType.PARK:
			return "res://Assets/OverworldBackgrounds/overworld_park.png"
		OverworldGrid.ScreenType.WATER:
			return "res://Assets/OverworldBackgrounds/overworld_water.png"
		OverworldGrid.ScreenType.DOCK:
			return "res://Assets/OverworldBackgrounds/overworld_dock.png"
		OverworldGrid.ScreenType.CATHEDRAL:
			return "res://Assets/OverworldBackgrounds/overworld_cathedral.png"
		OverworldGrid.ScreenType.SEWER_DISTRICT:
			return "res://Assets/OverworldBackgrounds/overworld_sewer_district.png"
		OverworldGrid.ScreenType.WASTELAND:
			return "res://Assets/OverworldBackgrounds/overworld_wasteland.png"
		OverworldGrid.ScreenType.RUINS:
			return "res://Assets/OverworldBackgrounds/overworld_ruins.png"
		_:
			return "res://Assets/OverworldBackgrounds/overworld_residential.png"


func _get_blocked_edges(col: int, row: int) -> Array:
	## Returns which edges of this screen are impassable (no valid/unlocked neighbor).
	var blocked: Array = []
	
	# Top edge
	if not grid.is_valid_screen(col, row - 1) or grid.is_screen_locked(col, row - 1):
		blocked.append("top")
	# Bottom edge
	if not grid.is_valid_screen(col, row + 1) or grid.is_screen_locked(col, row + 1):
		blocked.append("bottom")
	# Left edge
	if not grid.is_valid_screen(col - 1, row) or grid.is_screen_locked(col - 1, row):
		blocked.append("left")
	# Right edge
	if not grid.is_valid_screen(col + 1, row) or grid.is_screen_locked(col + 1, row):
		blocked.append("right")
	
	return blocked


func _spawn_pois(screen_node: Node2D, col: int, row: int) -> void:
	var pois := grid.get_pois(col, row)
	for poi_data in pois:
		var poi_pos: Vector2 = poi_data.get("position", Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT * 0.5))
		var poi_scene: String = poi_data.get("target_scene", GameConfig.SCENE_LEVEL_STREET)
		var poi_name: String = poi_data.get("name", "POI")
		var difficulty: String = poi_data.get("difficulty", "easy")
		
		var is_locked := _is_poi_locked(difficulty)
		
		if is_locked:
			_create_locked_poi_marker(screen_node, poi_pos, poi_name, difficulty)
		else:
			_create_poi_marker(screen_node, poi_pos, poi_scene, poi_name, poi_data)
		_spawn_threat_indicator(screen_node, poi_pos, col, row)

	# Sewer entrance on SEWER_DISTRICT screens
	var screen_type_here = grid.get_screen_type(col, row)
	if screen_type_here == OverworldGrid.ScreenType.SEWER_DISTRICT:
		_create_sewer_entrance(screen_node, Vector2(SCREEN_WIDTH * 0.5, SCREEN_HEIGHT * 0.5 - 40))


func _is_poi_locked(difficulty: String) -> bool:
	## Returns true if the player hasn't reached the level required for this difficulty.
	var player_level := 1
	if GameManager.player_stats:
		player_level = GameManager.player_stats.level
	
	match difficulty:
		"easy":
			return false  # Always available
		"medium":
			return player_level < 2
		"hard":
			return player_level < 4
		"very_hard":
			return player_level < 6
		_:
			return false


func _create_locked_poi_marker(parent: Node2D, local_pos: Vector2, poi_name: String, difficulty: String) -> void:
	## Create a grayed-out, locked POI marker that the player can't enter yet.
	var marker := Node2D.new()
	marker.name = "POI_Locked_" + poi_name
	marker.position = local_pos
	parent.add_child(marker)
	
	# Locked POI sprite — load from Assets/POI/
	var sprite := Sprite2D.new()
	var locked_tex_path := "res://Assets/POI/poi_door_locked.png"
	if ResourceLoader.exists(locked_tex_path):
		sprite.texture = load(locked_tex_path) as Texture2D
	else:
		var img := Image.create(48, 56, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.2, 0.2, 0.2, 0.7))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 2
	sprite.modulate = Color(0.6, 0.6, 0.6, 0.8)
	marker.add_child(sprite)
	var bh := 56  # Used by labels below for positioning
	
	# Lock icon
	var lock_label := Label.new()
	lock_label.text = "🔒"
	lock_label.add_theme_font_size_override("font_size", 10)
	lock_label.position = Vector2(-6, -bh * 0.5 - 4)
	lock_label.z_index = 10
	marker.add_child(lock_label)
	
	# Name (grayed out)
	var name_label := Label.new()
	name_label.text = poi_name
	name_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	name_label.add_theme_font_size_override("font_size", 7)
	name_label.position = Vector2(-20, -bh * 0.5 - 14)
	name_label.z_index = 10
	marker.add_child(name_label)
	
	# Difficulty requirement hint
	var req_level := _get_required_level(difficulty)
	var hint := Label.new()
	hint.text = "Lv%d+" % req_level
	hint.add_theme_color_override("font_color", Color(1.0, 0.4, 0.3))
	hint.add_theme_font_size_override("font_size", 7)
	hint.position = Vector2(-8, bh * 0.5 + 2)
	hint.z_index = 10
	marker.add_child(hint)


func _get_required_level(difficulty: String) -> int:
	match difficulty:
		"medium": return 2
		"hard": return 4
		"very_hard": return 6
		_: return 1


func _create_poi_marker(parent: Node2D, local_pos: Vector2, target_scene: String, poi_name: String, poi_data: Dictionary = {}) -> void:
	# Visual marker
	var marker := Node2D.new()
	marker.name = "POI_" + poi_name
	marker.position = local_pos
	parent.add_child(marker)
	
	# Load POI door sprite from assets
	var sprite := Sprite2D.new()
	var poi_tex_path := "res://Assets/POI/poi_door_unlocked.png"
	if ResourceLoader.exists(poi_tex_path):
		sprite.texture = load(poi_tex_path) as Texture2D
	else:
		# Fallback: simple colored rectangle
		var img := Image.create(48, 56, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.35, 0.2, 0.15))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 2
	marker.add_child(sprite)
	var bh := 56  # POI door sprite height, used for label positioning
	
	# Name label above the building
	var label := Label.new()
	label.text = poi_name
	label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.4))
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.add_theme_font_size_override("font_size", 8)
	label.position = Vector2(-label.size.x * 0.5 - 20, -bh * 0.5 - 14)
	label.z_index = 10
	marker.add_child(label)
	
	# Arrow/chevron indicator pointing down at the door
	var arrow := Label.new()
	arrow.text = "▼"
	arrow.add_theme_color_override("font_color", Color(0.0, 1.0, 0.3))
	arrow.add_theme_font_size_override("font_size", 10)
	arrow.position = Vector2(-4, -bh * 0.5 - 4)
	arrow.z_index = 10
	marker.add_child(arrow)
	
	# "Press E" hint
	var hint := Label.new()
	hint.text = "[E]"
	hint.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
	hint.add_theme_font_size_override("font_size", 7)
	hint.position = Vector2(-8, bh * 0.5 + 2)
	hint.z_index = 10
	marker.add_child(hint)
	
	# Interaction area (larger for easier triggering)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	marker.add_child(area)
	
	var area_col := CollisionShape2D.new()
	var area_shape := RectangleShape2D.new()
	area_shape.size = Vector2(56, 64)
	area_col.shape = area_shape
	area.add_child(area_col)
	
	area.body_entered.connect(_on_poi_entered.bind(target_scene, poi_data))
	area.body_exited.connect(_on_poi_exited)


func _on_poi_entered(body: Node2D, target_scene: String, poi_data: Dictionary = {}) -> void:
	if body.is_in_group("player"):
		# Store the target scene for when player presses interact
		body.set_meta("nearby_poi_scene", target_scene)
		# Store the full POI data dict so we can access pass_destination etc.
		body.set_meta("nearby_poi_data", poi_data)


func _check_poi_interaction() -> void:
	if not Input.is_action_just_pressed("interact"):
		return
	
	# Check double jump purchase from nearby NPC sellers
	if _try_double_jump_purchase():
		return
	
	# Check bandit encounter first
	if player.has_meta("nearby_bandit"):
		var bandit: Node2D = player.get_meta("nearby_bandit")
		if is_instance_valid(bandit):
			_start_bandit_encounter(bandit)
			return
	
	# Check stray dog adoption first
	if player.has_meta("nearby_stray_dog"):
		var stray_dog: Node2D = player.get_meta("nearby_stray_dog")
		if is_instance_valid(stray_dog):
			_adopt_stray_dog(stray_dog)
			return
	
	# Check POI entry
	if player.has_meta("nearby_poi_scene"):
		var scene: String = player.get_meta("nearby_poi_scene")
		if not scene.is_empty():
			# Save player position so they return to the same spot after exiting the scene
			GameManager.set_meta("saved_overworld_position", player.position)
			GameManager.set_meta("saved_overworld_cell", current_screen)
			# If this is a pass POI, store the destination so the pass level knows where to send the player
			if player.has_meta("nearby_poi_data"):
				var poi_data: Dictionary = player.get_meta("nearby_poi_data")
				if poi_data.has("pass_destination"):
					GameManager.set_meta("pass_destination", poi_data["pass_destination"])
				if poi_data.has("difficulty"):
					GameManager.set_meta("last_poi_difficulty", poi_data["difficulty"])
				var threat := BanditInvasion.get_poi_threat(current_screen.x, current_screen.y)
				GameManager.set_meta("last_poi_threat", threat)
			GameManager.change_scene.call_deferred(scene)


func _on_poi_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.remove_meta("nearby_poi_scene")
		if body.has_meta("nearby_poi_data"):
			body.remove_meta("nearby_poi_data")


func _create_sewer_entrance(parent: Node2D, local_pos: Vector2) -> void:
	## Create the sewer entrance POI. Locked until the player has the SewerKey.
	var has_key := false
	if GameManager.player_stats:
		has_key = GameManager.player_stats.has_item("SewerKey")

	var marker := Node2D.new()
	marker.name = "POI_Sewer_Entrance"
	marker.position = local_pos
	parent.add_child(marker)

	if not has_key:
		# Locked sewer entrance
		var sprite := Sprite2D.new()
		var locked_tex_path := "res://Assets/POI/poi_door_locked.png"
		if ResourceLoader.exists(locked_tex_path):
			sprite.texture = load(locked_tex_path) as Texture2D
		else:
			var img := Image.create(48, 56, false, Image.FORMAT_RGBA8)
			img.fill(Color(0.2, 0.2, 0.2, 0.7))
			sprite.texture = ImageTexture.create_from_image(img)
		sprite.z_index = 2
		sprite.modulate = Color(0.6, 0.6, 0.6, 0.8)
		marker.add_child(sprite)

		var lock_label := Label.new()
		lock_label.text = "🔒 Sewer"
		lock_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		lock_label.add_theme_font_size_override("font_size", 8)
		lock_label.position = Vector2(-20, -38)
		lock_label.z_index = 10
		marker.add_child(lock_label)

		var req_label := Label.new()
		req_label.text = "[Requires Sewer Key]"
		req_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.3))
		req_label.add_theme_font_size_override("font_size", 6)
		req_label.position = Vector2(-30, 30)
		req_label.z_index = 10
		marker.add_child(req_label)
	else:
		# Unlocked sewer entrance — functions as a normal POI
		var sprite := Sprite2D.new()
		var poi_tex_path := "res://Assets/POI/poi_door_unlocked.png"
		if ResourceLoader.exists(poi_tex_path):
			sprite.texture = load(poi_tex_path) as Texture2D
		else:
			var img := Image.create(48, 56, false, Image.FORMAT_RGBA8)
			img.fill(Color(0.15, 0.25, 0.1))
			sprite.texture = ImageTexture.create_from_image(img)
		sprite.z_index = 2
		marker.add_child(sprite)

		var name_label := Label.new()
		name_label.text = "Sewer Entrance"
		name_label.add_theme_color_override("font_color", Color(0.4, 1.0, 0.5))
		name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
		name_label.add_theme_constant_override("shadow_offset_x", 1)
		name_label.add_theme_constant_override("shadow_offset_y", 1)
		name_label.add_theme_font_size_override("font_size", 8)
		name_label.position = Vector2(-28, -38)
		name_label.z_index = 10
		marker.add_child(name_label)

		var arrow := Label.new()
		arrow.text = "▼"
		arrow.add_theme_color_override("font_color", Color(0.0, 1.0, 0.3))
		arrow.add_theme_font_size_override("font_size", 10)
		arrow.position = Vector2(-4, -28)
		arrow.z_index = 10
		marker.add_child(arrow)

		var hint := Label.new()
		hint.text = "[E]"
		hint.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
		hint.add_theme_font_size_override("font_size", 7)
		hint.position = Vector2(-8, 30)
		hint.z_index = 10
		marker.add_child(hint)

		# Interaction area
		var area := Area2D.new()
		area.collision_layer = 0
		area.collision_mask = 1
		marker.add_child(area)

		var area_col := CollisionShape2D.new()
		var area_shape := RectangleShape2D.new()
		area_shape.size = Vector2(56, 64)
		area_col.shape = area_shape
		area.add_child(area_col)

		var poi_data := {"name": "Sewer Entrance", "target_scene": GameConfig.SCENE_LEVEL_SEWER}
		area.body_entered.connect(_on_poi_entered.bind(GameConfig.SCENE_LEVEL_SEWER, poi_data))
		area.body_exited.connect(_on_poi_exited)


func _setup_camera() -> void:
	# Camera is a child of the player, so it follows automatically.
	# We use limits to lock the view to the current screen boundaries.
	if not is_instance_valid(camera):
		return
	camera.make_current()
	camera.position = Vector2.ZERO  # Centered on player
	camera.position_smoothing_enabled = false
	_update_camera_limits(current_screen)


func _update_camera_limits(screen_pos: Vector2i) -> void:
	if not is_instance_valid(camera):
		return
	var origin := grid.screen_to_world(screen_pos.x, screen_pos.y)
	camera.limit_left = int(origin.x)
	camera.limit_top = int(origin.y)
	camera.limit_right = int(origin.x + SCREEN_WIDTH)
	camera.limit_bottom = int(origin.y + SCREEN_HEIGHT)


func _setup_grid_layout() -> void:
	var region_id := "city_center"
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and region_mgr.get("current_region_id"):
		region_id = region_mgr.current_region_id
	
	match region_id:
		"city_center":
			_setup_city_center_layout()
		"broken_ski_slope":
			_setup_broken_ski_slope_layout()
		"drive_in_theater":
			_setup_drive_in_theater_layout()
		"wasteland":
			_setup_wasteland_layout()
		"dilapidated_city":
			_setup_dilapidated_city_layout()


func _setup_city_center_layout() -> void:
	# Define the city layout — which screen type goes where
	# Row 0 (north): Park (start), residential, commercial, water
	grid.set_screen_type(0, 0, OverworldGrid.ScreenType.PARK)
	grid.set_screen_type(1, 0, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(2, 0, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(3, 0, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(4, 0, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(5, 0, OverworldGrid.ScreenType.SEWER_DISTRICT)
	grid.set_screen_type(6, 0, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(7, 0, OverworldGrid.ScreenType.DOCK)
	
	# Row 1
	grid.set_screen_type(0, 1, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(1, 1, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(2, 1, OverworldGrid.ScreenType.CATHEDRAL)
	grid.set_screen_type(3, 1, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(4, 1, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(5, 1, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(6, 1, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(7, 1, OverworldGrid.ScreenType.DOCK)
	
	# Row 2
	grid.set_screen_type(0, 2, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(1, 2, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(2, 2, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(3, 2, OverworldGrid.ScreenType.SEWER_DISTRICT)
	grid.set_screen_type(4, 2, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(5, 2, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(6, 2, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(7, 2, OverworldGrid.ScreenType.DOCK)
	
	# Row 3 (middle)
	grid.set_screen_type(0, 3, OverworldGrid.ScreenType.CATHEDRAL)
	grid.set_screen_type(1, 3, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(2, 3, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(3, 3, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(4, 3, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(5, 3, OverworldGrid.ScreenType.COMMERCIAL)
	grid.set_screen_type(6, 3, OverworldGrid.ScreenType.SEWER_DISTRICT)
	grid.set_screen_type(7, 3, OverworldGrid.ScreenType.DOCK)
	
	# Row 4
	grid.set_screen_type(0, 4, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(1, 4, OverworldGrid.ScreenType.SEWER_DISTRICT)
	grid.set_screen_type(2, 4, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(3, 4, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(4, 4, OverworldGrid.ScreenType.CATHEDRAL)
	grid.set_screen_type(5, 4, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(6, 4, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(7, 4, OverworldGrid.ScreenType.DOCK)
	
	# Row 5 (south)
	grid.set_screen_type(0, 5, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(1, 5, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(2, 5, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(3, 5, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(4, 5, OverworldGrid.ScreenType.RESIDENTIAL)
	grid.set_screen_type(5, 5, OverworldGrid.ScreenType.DOCK)
	grid.set_screen_type(6, 5, OverworldGrid.ScreenType.DOCK)
	grid.set_screen_type(7, 5, OverworldGrid.ScreenType.CATHEDRAL)
	
	# Lock water/impassable screens
	grid.lock_screen(7, 4)
	
	# --- All 23 POIs ---
	# Row 0
	grid.add_poi(0, 0, {
		"position": Vector2(1400, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Park Pavilion",
		"level_type": "street",
		"difficulty": "easy",
	})
	grid.add_poi(1, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Luciano's Brothel",
		"level_type": "street",
		"difficulty": "easy",
	})
	grid.add_poi(3, 0, {
		"position": Vector2(1200, 220),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Gino's Restaurant",
		"level_type": "street",
		"difficulty": "easy",
	})
	grid.add_poi(5, 0, {
		"position": Vector2(1300, 240),
		"target_scene": GameConfig.SCENE_LEVEL_CATHEDRAL,
		"name": "Police Station",
		"level_type": "cathedral",
		"difficulty": "hard",
	})
	grid.add_poi(7, 0, {
		"position": Vector2(1100, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Harbor Storage",
		"level_type": "street",
		"difficulty": "medium",
	})
	
	# Row 1
	grid.add_poi(0, 1, {
		"position": Vector2(1280, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Tenement Block",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(2, 1, {
		"position": Vector2(1320, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Club Nero",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(4, 1, {
		"position": Vector2(1240, 220),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Underground Garage",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(6, 1, {
		"position": Vector2(1280, 250),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Seaside Club",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(7, 1, {
		"position": Vector2(1200, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Dock Workers",
		"level_type": "street",
		"difficulty": "medium",
	})
	
	# Row 2
	grid.add_poi(0, 2, {
		"position": Vector2(1280, 240),
		"target_scene": GameConfig.SCENE_LEVEL_CATHEDRAL,
		"name": "The Cathedral",
		"level_type": "cathedral",
		"difficulty": "hard",
	})
	grid.add_poi(4, 2, {
		"position": Vector2(1300, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Warehouse",
		"level_type": "street",
		"difficulty": "medium",
	})
	
	# Row 3
	grid.add_poi(0, 3, {
		"position": Vector2(1280, 240),
		"target_scene": GameConfig.SCENE_LEVEL_SEWER,
		"name": "Basement Speakeasy",
		"level_type": "sewer",
		"difficulty": "medium",
	})
	grid.add_poi(2, 3, {
		"position": Vector2(1260, 230),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Pawn Shop",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(5, 3, {
		"position": Vector2(1300, 250),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Nightclub",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(7, 3, {
		"position": Vector2(1200, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Smugglers Den",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 4
	grid.add_poi(0, 4, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Junkyard",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(3, 4, {
		"position": Vector2(1240, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Tenement Basement",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(4, 4, {
		"position": Vector2(1300, 230),
		"target_scene": GameConfig.SCENE_LEVEL_SEWER,
		"name": "Sewer Access",
		"level_type": "sewer",
		"difficulty": "hard",
	})
	grid.add_poi(7, 4, {
		"position": Vector2(1200, 250),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Shipyard",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 5
	grid.add_poi(1, 5, {
		"position": Vector2(1280, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Foundry",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(4, 5, {
		"position": Vector2(1260, 250),
		"target_scene": GameConfig.SCENE_LEVEL_SEWER,
		"name": "Rail Yard",
		"level_type": "sewer",
		"difficulty": "very_hard",
	})
	grid.add_poi(7, 5, {
		"position": Vector2(1200, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Coastal Fortress",
		"level_type": "street",
		"difficulty": "very_hard",
	})
	
	# --- New City Combat POIs (21 entries) ---
	# Row 0 (Uptown — Easy/Medium)
	grid.add_poi(2, 0, {
		"position": Vector2(1300, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Tailor's Workshop",
		"level_type": "street",
		"difficulty": "easy",
	})
	grid.add_poi(4, 0, {
		"position": Vector2(1400, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Rooftop Garden",
		"level_type": "street",
		"difficulty": "easy",
	})
	
	# Row 1 (Midtown — Medium)
	grid.add_poi(1, 1, {
		"position": Vector2(1200, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Barber's Basement",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(3, 1, {
		"position": Vector2(1350, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Printing Press",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(5, 1, {
		"position": Vector2(1500, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Radio Station",
		"level_type": "street",
		"difficulty": "medium",
	})
	
	# Row 2 (Mid-City — Medium/Hard)
	grid.add_poi(1, 2, {
		"position": Vector2(1250, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Tenement Rooftop",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(2, 2, {
		"position": Vector2(1400, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Bookmaker's Office",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(3, 2, {
		"position": Vector2(1150, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Bakery Cellar",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(5, 2, {
		"position": Vector2(1300, 300),
		"target_scene": GameConfig.SCENE_LEVEL_CATHEDRAL,
		"name": "Abandoned School",
		"level_type": "cathedral",
		"difficulty": "hard",
	})
	grid.add_poi(6, 2, {
		"position": Vector2(1500, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Factory Floor",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 3 (Mid-City — Medium/Hard)
	grid.add_poi(1, 3, {
		"position": Vector2(1200, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Wine Cellar",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(3, 3, {
		"position": Vector2(1350, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Laundromat",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(6, 3, {
		"position": Vector2(1450, 240),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Alley Gym",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 4 (South — Hard)
	grid.add_poi(1, 4, {
		"position": Vector2(1250, 300),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Scrapyard Office",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(2, 4, {
		"position": Vector2(1400, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Condemned Apartments",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(5, 4, {
		"position": Vector2(1300, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Chemical Plant",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 5 (South Industrial — Hard/Very Hard)
	grid.add_poi(0, 5, {
		"position": Vector2(1200, 300),
		"target_scene": GameConfig.SCENE_LEVEL_SEWER,
		"name": "Sewer Overflow",
		"level_type": "sewer",
		"difficulty": "hard",
	})
	grid.add_poi(2, 5, {
		"position": Vector2(1350, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Abandoned Depot",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(3, 5, {
		"position": Vector2(1500, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Coal Yard",
		"level_type": "street",
		"difficulty": "very_hard",
	})
	grid.add_poi(5, 5, {
		"position": Vector2(1150, 300),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Dry Dock",
		"level_type": "street",
		"difficulty": "very_hard",
	})
	grid.add_poi(6, 5, {
		"position": Vector2(1400, 280),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Cargo Terminal",
		"level_type": "street",
		"difficulty": "very_hard",
	})
	
	# --- Pass POIs (4 entries) ---
	# Intra-city passes
	grid.add_poi(6, 0, {
		"position": Vector2(1100, 240),
		"target_scene": GameConfig.SCENE_LEVEL_PASS,
		"name": "Bridge Tollhouse",
		"level_type": "pass",
		"difficulty": "medium",
		"pass_destination": Vector2i(6, 4),
	})
	grid.add_poi(4, 3, {
		"position": Vector2(1300, 280),
		"target_scene": GameConfig.SCENE_LEVEL_PASS,
		"name": "Subway Entrance",
		"level_type": "pass",
		"difficulty": "medium",
		"pass_destination": Vector2i(4, 0),
	})
	
	# Inter-region passes
	grid.add_poi(7, 2, {
		"position": Vector2(1500, 300),
		"target_scene": GameConfig.SCENE_LEVEL_PASS,
		"name": "Dock Tunnel",
		"level_type": "pass",
		"difficulty": "hard",
		"pass_destination": "drive_in_theater",
	})
	grid.add_poi(6, 4, {
		"position": Vector2(1600, 260),
		"target_scene": GameConfig.SCENE_LEVEL_PASS,
		"name": "Rail Underpass",
		"level_type": "pass",
		"difficulty": "hard",
		"pass_destination": "broken_ski_slope",
	})


func _setup_broken_ski_slope_layout() -> void:
	# Define screen types for Broken Ski Slope (4x3)
	for x in range(4):
		for y in range(3):
			grid.set_screen_type(x, y, OverworldGrid.ScreenType.RESIDENTIAL) # default
			
	grid.set_screen_type(1, 0, OverworldGrid.ScreenType.SEWER_DISTRICT) # crevasse
	grid.set_screen_type(3, 0, OverworldGrid.ScreenType.PARK) # avalanche field
	grid.set_screen_type(3, 1, OverworldGrid.ScreenType.CATHEDRAL) # hermit chapel
	grid.set_screen_type(3, 2, OverworldGrid.ScreenType.DOCK) # gondola graveyard
	
	# Add POIs
	grid.add_poi(2, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Summit Lifthouse",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(0, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Slope Base",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(1, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Ski Lodge",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(3, 0, {
		"position": Vector2(1280, 260),
		"target_scene": "res://scenes/levels/broken_ski_slope/avalanche_field.tscn",
		"name": "Avalanche Field",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(3, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_CATHEDRAL,
		"name": "Hermit Chapel",
		"level_type": "cathedral",
		"difficulty": "hard",
	})
	grid.add_poi(3, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Gondola Graveyard",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(1, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_SEWER,
		"name": "Ice Crevasse",
		"level_type": "sewer",
		"difficulty": "medium",
	})
	grid.add_poi(0, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Patrol Tower",
		"level_type": "street",
		"difficulty": "medium",
	})


func _setup_drive_in_theater_layout() -> void:
	# Define screen types for Drive-In (3x3)
	for x in range(3):
		for y in range(3):
			grid.set_screen_type(x, y, OverworldGrid.ScreenType.COMMERCIAL) # default
			
	grid.set_screen_type(0, 2, OverworldGrid.ScreenType.INDUSTRIAL) # cadillacs
	grid.set_screen_type(1, 2, OverworldGrid.ScreenType.INDUSTRIAL)
	grid.set_screen_type(2, 1, OverworldGrid.ScreenType.CATHEDRAL) # boss arena
	
	# Add POIs
	grid.add_poi(0, 0, {
		"position": Vector2(1280, 260),
		"target_scene": "res://scenes/levels/drive_in_theater/projection_booth.tscn",
		"name": "Projection Booth",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(0, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Screen Tower",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(1, 1, {
		"position": Vector2(1280, 260),
		"target_scene": "res://scenes/levels/drive_in_theater/concession_stand.tscn",
		"name": "Concession Stand",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(2, 0, {
		"position": Vector2(1280, 260),
		"target_scene": "res://scenes/levels/drive_in_theater/ticket_gatehouse.tscn",
		"name": "Ticket Gate",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(2, 1, {
		"position": Vector2(1280, 260),
		"target_scene": "res://scenes/levels/drive_in_theater/park_boss_arena.tscn",
		"name": "Reel King Arena",
		"level_type": "cathedral",
		"difficulty": "hard",
	})
	grid.add_poi(2, 2, {
		"position": Vector2(1280, 260),
		"target_scene": "res://scenes/levels/drive_in_theater/restroom_block.tscn",
		"name": "Restroom Block",
		"level_type": "street",
		"difficulty": "medium",
	})


func _setup_wasteland_layout() -> void:
	# Define screen types for Wasteland (4x3) — Mad Max desert theme
	# Open desert sand, wrecked vehicles, scrap fortresses, dust storms
	for x in range(4):
		for y in range(3):
			grid.set_screen_type(x, y, OverworldGrid.ScreenType.WASTELAND)
	
	# Variation: scrap fortress (industrial scrapyard vibe)
	grid.set_screen_type(1, 1, OverworldGrid.ScreenType.INDUSTRIAL)
	# Canyon passage — the gate to the dilapidated city
	grid.set_screen_type(3, 1, OverworldGrid.ScreenType.SEWER_DISTRICT)
	# Burned-out fuel depot
	grid.set_screen_type(0, 2, OverworldGrid.ScreenType.INDUSTRIAL)
	# Dry lakebed with mirages
	grid.set_screen_type(2, 2, OverworldGrid.ScreenType.WASTELAND)
	
	# --- Wasteland POIs (8 total) ---
	# Row 0: Desert border and outposts
	grid.add_poi(0, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Border Checkpoint",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(2, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Radio Mast Ruins",
		"level_type": "street",
		"difficulty": "medium",
	})
	grid.add_poi(3, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Overturned Tanker",
		"level_type": "street",
		"difficulty": "medium",
	})
	
	# Row 1: Core wasteland — fortresses and the canyon gate
	grid.add_poi(1, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Scrap Fortress",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(2, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "War Rig Graveyard",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(3, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Gatekeeper Canyon",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 2: Southern wasteland — fuel and scrap
	grid.add_poi(0, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Burned Fuel Depot",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(1, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Scrap Depot",
		"level_type": "street",
		"difficulty": "medium",
	})


func _setup_dilapidated_city_layout() -> void:
	# Define screen types for Dilapidated City (4x4) — Ruined metropolis, final boss territory
	# Crumbling skyscrapers, collapsed overpasses, rubble-choked streets, eerie silence
	for x in range(4):
		for y in range(4):
			grid.set_screen_type(x, y, OverworldGrid.ScreenType.RUINS)
	
	# Variation tiles for visual interest
	grid.set_screen_type(0, 0, OverworldGrid.ScreenType.RUINS)       # Outskirts entry
	grid.set_screen_type(1, 0, OverworldGrid.ScreenType.INDUSTRIAL)  # Collapsed factory
	grid.set_screen_type(2, 1, OverworldGrid.ScreenType.CATHEDRAL)   # Grand Cathedral Ruins
	grid.set_screen_type(0, 2, OverworldGrid.ScreenType.SEWER_DISTRICT)  # Flooded undercity
	grid.set_screen_type(3, 2, OverworldGrid.ScreenType.RUINS)       # Throne approach
	grid.set_screen_type(3, 3, OverworldGrid.ScreenType.CATHEDRAL)   # Maestro Palace (final boss)
	
	# --- Dilapidated City POIs (10 total) ---
	# Row 0: Northern outskirts — entry from wasteland
	grid.add_poi(0, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Ruined Gate",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(1, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Collapsed Factory",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(3, 0, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Shattered Tower",
		"level_type": "street",
		"difficulty": "hard",
	})
	
	# Row 1: Inner ruins — crumbling infrastructure
	grid.add_poi(0, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Broken Overpass",
		"level_type": "street",
		"difficulty": "hard",
	})
	grid.add_poi(1, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_PASS,
		"name": "Broken Tollgate",
		"level_type": "pass",
		"difficulty": "hard",
	})
	grid.add_poi(2, 1, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_CATHEDRAL,
		"name": "Grand Cathedral Ruins",
		"level_type": "cathedral",
		"difficulty": "very_hard",
	})
	
	# Row 2: Deep city — flooded sections and approach
	grid.add_poi(0, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_SEWER,
		"name": "Flooded Undercity",
		"level_type": "sewer",
		"difficulty": "hard",
	})
	grid.add_poi(2, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Rubble Arena",
		"level_type": "street",
		"difficulty": "very_hard",
	})
	grid.add_poi(3, 2, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Throne Approach",
		"level_type": "street",
		"difficulty": "very_hard",
	})
	
	# Row 3: Final boss row
	grid.add_poi(3, 3, {
		"position": Vector2(1280, 260),
		"target_scene": GameConfig.SCENE_LEVEL_STREET,
		"name": "Maestro Palace",
		"level_type": "street",
		"difficulty": "very_hard",
	})


func _setup_player_sprite() -> void:
	var sprite: Sprite2D = player.get_node("Sprite2D")
	if sprite and sprite.texture == null:
		# Try loading the overworld Charlie sprite
		var tex_path := "res://Assets/Characters/charlie_overworld.png"
		if ResourceLoader.exists(tex_path):
			sprite.texture = load(tex_path) as Texture2D
			# Scale down to match collision box (~16x16 target)
			var tex_size := sprite.texture.get_size()
			if tex_size.x > 32:
				var target_width := 16.0
				var scale_factor := target_width / tex_size.x
				sprite.scale = Vector2(scale_factor, scale_factor)
		else:
			# Fallback: visible colored square (white shirt, dark suit)
			var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
			img.fill(Color(0.0, 0.0, 0.0, 0.0))
			# Body (dark tuxedo)
			for x in range(3, 13):
				for y in range(5, 14):
					img.set_pixel(x, y, Color(0.15, 0.15, 0.2))
			# Head (skin tone)
			for x in range(5, 11):
				for y in range(1, 6):
					img.set_pixel(x, y, Color(0.85, 0.7, 0.55))
			# White shirt front
			for x in range(6, 10):
				for y in range(6, 12):
					img.set_pixel(x, y, Color(0.9, 0.88, 0.82))
			sprite.texture = ImageTexture.create_from_image(img)


func _setup_player_collision() -> void:
	var col_shape: CollisionShape2D = player.get_node("CollisionShape2D")
	if col_shape and col_shape.shape == null:
		var shape := RectangleShape2D.new()
		shape.size = Vector2(10, 14)
		col_shape.shape = shape


# --- Bandit Invasion Integration ---

func _initialize_bandit_invasion() -> void:
	## Collect all POI grid positions and pass them to the BanditInvasion autoload.
	var poi_list: Array[Vector2i] = []
	for col in range(grid.GRID_WIDTH):
		for row in range(grid.GRID_HEIGHT):
			var pois := grid.get_pois(col, row)
			if pois.size() > 0:
				poi_list.append(Vector2i(col, row))
	BanditInvasion.initialize_pois(poi_list)
	
	# Seed initial threat on several POIs so bandits are visible from the start
	BanditInvasion.set_poi_threat(1, 0, 1.0)   # Luciano's Brothel
	BanditInvasion.set_poi_threat(2, 1, 1.5)   # Club Nero
	BanditInvasion.set_poi_threat(4, 1, 2.0)   # Underground Garage
	BanditInvasion.set_poi_threat(0, 2, 2.5)   # The Cathedral
	BanditInvasion.set_poi_threat(0, 3, 1.0)   # Basement Speakeasy
	BanditInvasion.set_poi_threat(7, 3, 3.0)   # Smugglers Den


func _on_threat_changed(col: int, row: int, new_threat: float) -> void:
	## Called when any POI's threat level changes. Updates visual indicators.
	var key := "%d_%d" % [col, row]
	if _threat_indicators.has(key) and is_instance_valid(_threat_indicators[key]):
		var indicator: Sprite2D = _threat_indicators[key]
		indicator.modulate = BanditInvasion.get_threat_color(new_threat)
		indicator.visible = new_threat > 0.0


func _update_threat_indicators() -> void:
	## Refresh threat indicator colors each frame for smooth visual feedback.
	var keys_to_remove: Array = []
	for key in _threat_indicators.keys():
		var indicator = _threat_indicators[key]
		if not is_instance_valid(indicator):
			keys_to_remove.append(key)
			continue
		var parts: PackedStringArray = key.split("_")
		if parts.size() < 2:
			continue
		var col: int = int(parts[0])
		var row: int = int(parts[1])
		var threat := BanditInvasion.get_poi_threat(col, row)
		indicator.modulate = BanditInvasion.get_threat_color(threat)
		indicator.visible = threat > 0.0
		# Pulse effect for max threat
		if threat >= 5.0:
			var pulse := absf(sin(Time.get_ticks_msec() * 0.005))
			indicator.modulate.a = lerpf(0.5, 1.0, pulse)
	for key in keys_to_remove:
		_threat_indicators.erase(key)


func _spawn_threat_indicator(parent: Node2D, local_pos: Vector2, col: int, row: int) -> void:
	## Create a small colored circle above a POI marker to show threat level.
	var indicator := Sprite2D.new()
	indicator.name = "ThreatIndicator"
	
	# Load threat indicator from assets
	var threat_tex_path := "res://Assets/POI/poi_threat_indicator.png"
	if ResourceLoader.exists(threat_tex_path):
		indicator.texture = load(threat_tex_path) as Texture2D
	else:
		var img := Image.create(10, 10, false, Image.FORMAT_RGBA8)
		var center := Vector2(5, 5)
		for x in range(10):
			for y in range(10):
				if Vector2(x, y).distance_to(center) <= 4.5:
					img.set_pixel(x, y, Color(1.0, 1.0, 1.0))
		indicator.texture = ImageTexture.create_from_image(img)
	
	indicator.position = local_pos + Vector2(0, -24)
	indicator.visible = false
	indicator.z_index = 5
	parent.add_child(indicator)

	var key := "%d_%d" % [col, row]
	_threat_indicators[key] = indicator


func _spawn_npcs(parent: Node2D, col: int, row: int) -> void:
	## Spawn NPCs for the current screen using PlacementRegistry data.
	# Determine the active region_id (defaults to city_center for legacy/editor play)
	var region_id := OverworldRegionManager.current_region_id if OverworldRegionManager else "city_center"

	# Query PlacementRegistry for all NPCs that belong on this screen
	var spawned_from_registry := false
	if PlacementRegistry and PlacementRegistry.placements.size() > 0:
		var npc_entries: Array = PlacementRegistry.get_placements_for_screen(region_id, col, row)
		for entry in npc_entries:
			var npc_id: String = entry.get("npc_id", "")
			if npc_id.is_empty():
				continue
			spawned_from_registry = true
			# Determine spawn position — spread NPCs across the screen using a
			# deterministic hash so they stay consistent between screen loads.
			var pos := _get_npc_spawn_position(npc_id, col, row)
			# Use specialized creators for NPCs that have custom scripts
			match npc_id:
				"woman":
					_create_woman_npc(parent, pos)
				"cathedral_priest":
					_create_priest_npc(parent, pos)
				_:
					var display_name := _npc_id_to_display_name(npc_id)
					var color := _get_npc_color_from_roles(entry.get("roles", []))
					_create_generic_npc(parent, pos, npc_id, display_name, color)

	# Fallback: if PlacementRegistry had no data, use legacy hardcoded spawns
	if not spawned_from_registry:
		_spawn_npcs_legacy(parent, col, row)

	# Stray dog at (3, 1) — residential street
	if col == 3 and row == 1:
		_create_stray_dog(parent, Vector2(1400, 300))

	# Spawn bandit patrols on screens with threat
	var threat := BanditInvasion.get_poi_threat(col, row)
	if threat > 0.0:
		var bandit_count := maxi(1, int(threat))
		for i in range(bandit_count):
			var patrol_x := 1280.0 + randf_range(-300.0, 300.0)
			# Keep bandits on the road (horizontal road is at y ~216-264)
			var patrol_y := 240.0 + randf_range(-20.0, 20.0)
			_create_bandit_patrol(parent, Vector2(patrol_x, patrol_y))


func _spawn_npcs_legacy(parent: Node2D, col: int, row: int) -> void:
	## Legacy hardcoded NPC spawns — used as fallback when PlacementRegistry is empty.
	if col == 0 and row == 0:
		_create_woman_npc(parent, Vector2(1280, 280))
	if col == 2 and row == 3:
		_create_generic_npc(parent, Vector2(1220, 230), "pawn_shop_owner", "Pawn Shop Owner", Color(0.5, 0.4, 0.2))
	if col == 0 and row == 2:
		_create_priest_npc(parent, Vector2(1240, 240))
	if col == 7 and row == 1:
		_create_generic_npc(parent, Vector2(1160, 240), "dock_foreman", "Dock Foreman", Color(0.4, 0.3, 0.2))
	if col == 5 and row == 3:
		_create_generic_npc(parent, Vector2(1260, 250), "nightclub_singer", "Nightclub Singer", Color(0.7, 0.2, 0.3))
	# Jimmy the Tuba Kid — always sells DoubleJump, spawns adjacent to start
	if col == 1 and row == 0:
		_create_jimmy_tuba_kid(parent, Vector2(1300, 240))
	# Random NPC double jump sellers on a few other screens
	if not _player_has_double_jump():
		if (col == 0 and row == 1) or (col == 3 and row == 1) or (col == 2 and row == 2):
			var rng := RandomNumberGenerator.new()
			rng.seed = hash("dj_seller_%d_%d" % [col, row])
			if rng.randf() < 0.5:
				var pos := Vector2(rng.randf_range(900, 1600), rng.randf_range(180, 300))
				_create_double_jump_seller(parent, pos, "wandering_merchant_%d_%d" % [col, row])


func _get_npc_spawn_position(npc_id: String, col: int, row: int) -> Vector2:
	## Returns a deterministic position for an NPC on the given screen.
	## Uses a hash of the npc_id to spread NPCs across the full screen
	## width while keeping them on walkable road areas.
	var h := hash(npc_id + str(col) + str(row))
	var rng := RandomNumberGenerator.new()
	rng.seed = h
	# Spread across the full screen width (with margin from edges)
	var x := rng.randf_range(200.0, float(SCREEN_WIDTH) - 200.0)
	# Place on the horizontal road band (y ~216-264) with some variation
	var road_y := float(SCREEN_HEIGHT) * 0.5
	var y := road_y + rng.randf_range(-30.0, 30.0)
	# Nudge away from vertical road intersections to avoid overlap
	for rx in [640.0, 1280.0, 1920.0]:
		if absf(x - rx) < 40.0:
			x += 60.0 if x >= rx else -60.0
	return Vector2(x, y)


func _npc_id_to_display_name(npc_id: String) -> String:
	## Converts an npc_id like "deputy_mire" to a display name like "Deputy Mire".
	var parts := npc_id.split("_")
	var result := ""
	for i in range(parts.size()):
		var part: String = parts[i]
		if part.is_empty():
			continue
		if result.length() > 0:
			result += " "
		# Keep "the" lowercase unless it's the first word
		if part == "the" and i > 0:
			result += part
		else:
			result += part.capitalize()
	return result


func _get_npc_color_from_roles(roles: Array) -> Color:
	## Returns a sprite fallback color based on the NPC's primary role.
	if roles.size() == 0:
		return Color(0.4, 0.4, 0.45)
	var primary_role: String = roles[0]
	match primary_role:
		"QuestGiver":
			return Color(0.8, 0.6, 0.1)
		"Shopkeeper":
			return Color(0.2, 0.6, 0.3)
		"Informant":
			return Color(0.3, 0.4, 0.7)
		"Ally":
			return Color(0.2, 0.5, 0.6)
		"Ambient":
			return Color(0.45, 0.4, 0.38)
		_:
			return Color(0.4, 0.4, 0.45)


func _create_woman_npc(parent: Node2D, local_pos: Vector2) -> void:
	## Create the Woman NPC at the given position.
	var npc := CharacterBody2D.new()
	npc.set_script(load("res://scripts/npc/woman_npc.gd"))
	npc.name = "WomanNPC"
	npc.position = local_pos
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.add_to_group("npcs")
	
	# Sprite
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var tex := _load_npc_texture("npc_woman.png")
	if tex:
		sprite.texture = tex
	else:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.2, 0.3, 0.7))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 4
	npc.add_child(sprite)
	
	# Name label
	var name_label := Label.new()
	name_label.text = "Woman"
	name_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.8))
	name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	name_label.add_theme_constant_override("shadow_offset_x", 1)
	name_label.add_theme_constant_override("shadow_offset_y", 1)
	name_label.add_theme_font_size_override("font_size", 7)
	name_label.position = Vector2(-12, -18)
	name_label.z_index = 10
	npc.add_child(name_label)
	
	# Speech bubble indicator
	var bubble := Label.new()
	bubble.name = "SpeechBubble"
	bubble.text = "💬"
	bubble.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	bubble.add_theme_font_size_override("font_size", 10)
	bubble.position = Vector2(6, -16)
	bubble.z_index = 10
	npc.add_child(bubble)
	
	# Collision shape (for CharacterBody2D)
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 14)
	col_shape.shape = shape
	npc.add_child(col_shape)
	
	# Interaction area
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1  # Detect player
	npc.add_child(area)
	
	var area_col := CollisionShape2D.new()
	var area_shape := CircleShape2D.new()
	area_shape.radius = 20.0
	area_col.shape = area_shape
	area.add_child(area_col)
	
	parent.add_child(npc)


func _create_generic_npc(parent: Node2D, local_pos: Vector2, npc_id: String, display_name: String, color: Color) -> void:
	## Create a generic NPC with dialogue support at the given position.
	var npc := CharacterBody2D.new()
	if npc_id.begins_with("proc_npc_"):
		npc.set_script(ProceduralNPCScript)
	else:
		npc.set_script(NPCBaseScript)
	npc.name = "NPC_" + npc_id
	npc.position = local_pos
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.add_to_group("npcs")
	npc.set("npc_name", display_name)
	npc.set("npc_id", npc_id)
	
	# Set fallback dialogue lines in case JSON data isn't loaded
	var fallback_lines: Array[String] = _get_npc_fallback_lines(npc_id)
	npc.set("dialogue_lines", fallback_lines)
	
	# Sprite — load from Assets/NPCs/ if available
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var npc_file_map := {
		"pawn_shop_owner": "npc_pawn_shop_owner.png",
		"dock_foreman": "npc_dock_foreman.png",
		"nightclub_singer": "npc_nightclub_singer.png",
	}
	var tex: Texture2D = null
	if npc_file_map.has(npc_id):
		tex = _load_npc_texture(npc_file_map[npc_id])
	if tex:
		sprite.texture = tex
		sprite.z_index = 4
		npc.add_child(sprite)
	elif npc_id.begins_with("proc_npc_"):
		# Procedural NPC — use NPCAppearance for a unique human look
		sprite.visible = false
		npc.add_child(sprite)
		var appearance_script := load("res://scripts/npc/npc_appearance.gd")
		if appearance_script:
			var appearance := Node2D.new()
			appearance.set_script(appearance_script)
			appearance.set("appearance_seed", hash(npc_id))
			# Apply role-based tint to outfit color
			var roles_arr: Variant = npc.get("roles") if npc.has_method("get") else []
			if roles_arr is Array:
				if roles_arr.has("Cursed"):
					appearance.set("role_tint", Color(0.3, 1.0, 0.4))
				elif roles_arr.has("Shopkeeper"):
					appearance.set("role_tint", Color(1.0, 0.95, 0.6))
			appearance.z_index = 4
			npc.add_child(appearance)
	else:
		# Generic fallback colored square
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(color)
		sprite.texture = ImageTexture.create_from_image(img)
		sprite.z_index = 4
		npc.add_child(sprite)
	
	# Name label above head
	var name_label := Label.new()
	name_label.text = display_name
	name_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.8))
	name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	name_label.add_theme_constant_override("shadow_offset_x", 1)
	name_label.add_theme_constant_override("shadow_offset_y", 1)
	name_label.add_theme_font_size_override("font_size", 7)
	name_label.position = Vector2(-20, -18)
	name_label.z_index = 10
	npc.add_child(name_label)
	
	# Speech bubble indicator "..."
	var bubble := Label.new()
	bubble.name = "SpeechBubble"
	bubble.text = "💬"
	bubble.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	bubble.add_theme_font_size_override("font_size", 10)
	bubble.position = Vector2(6, -16)
	bubble.z_index = 10
	npc.add_child(bubble)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 14)
	col_shape.shape = shape
	npc.add_child(col_shape)
	
	# Interaction area (larger radius for easier triggering)
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1
	npc.add_child(area)
	
	var area_col := CollisionShape2D.new()
	var area_shape := CircleShape2D.new()
	area_shape.radius = 28.0
	area_col.shape = area_shape
	area.add_child(area_col)
	
	parent.add_child(npc)


func _create_priest_npc(parent: Node2D, local_pos: Vector2) -> void:
	## Create Father Dominic, the Cathedral priest with the crucifix quest.
	var npc := CharacterBody2D.new()
	npc.set_script(load("res://scripts/npc/priest_npc.gd"))
	npc.name = "NPC_cathedral_priest"
	npc.position = local_pos
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.add_to_group("npcs")
	npc.set("npc_name", "Father Dominic")
	npc.set("npc_id", "cathedral_priest")
	
	# Sprite — load from Assets/NPCs/
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var tex := _load_npc_texture("npc_priest.png")
	if tex:
		sprite.texture = tex
	else:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.1, 0.1, 0.12))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 4
	npc.add_child(sprite)
	
	# Name label
	var name_label := Label.new()
	name_label.text = "Father Dominic"
	name_label.add_theme_color_override("font_color", Color(1.0, 1.0, 0.8))
	name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	name_label.add_theme_constant_override("shadow_offset_x", 1)
	name_label.add_theme_constant_override("shadow_offset_y", 1)
	name_label.add_theme_font_size_override("font_size", 7)
	name_label.position = Vector2(-24, -18)
	name_label.z_index = 10
	npc.add_child(name_label)
	
	# Speech bubble indicator
	var bubble := Label.new()
	bubble.name = "SpeechBubble"
	bubble.text = "💬"
	bubble.add_theme_color_override("font_color", Color(0.3, 0.9, 1.0))
	bubble.add_theme_font_size_override("font_size", 10)
	bubble.position = Vector2(6, -16)
	bubble.z_index = 10
	npc.add_child(bubble)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 14)
	col_shape.shape = shape
	npc.add_child(col_shape)
	
	# Interaction area
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1
	npc.add_child(area)
	
	var area_col := CollisionShape2D.new()
	var area_shape := CircleShape2D.new()
	area_shape.radius = 28.0
	area_col.shape = area_shape
	area.add_child(area_col)
	
	parent.add_child(npc)


func _load_npc_texture(npc_file: String) -> Texture2D:
	## Load an NPC texture from Assets/NPCs/. Returns null if not found.
	var path := "res://Assets/NPCs/%s" % npc_file
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


func _get_npc_fallback_lines(npc_id: String) -> Array[String]:
	## Returns fallback dialogue lines for NPCs when JSON data isn't available.
	match npc_id:
		"pawn_shop_owner":
			return ["What do you want? I buy and sell, nothing more.", "Got some interesting items today. Take a look.", "You break it, you buy it."]
		"cathedral_priest":
			return ["Welcome, my son. This is a place of peace.", "The Lord works in mysterious ways.", "Have you heard the organ play at midnight?"]
		"dock_foreman":
			return ["You don't look like you belong here, fancy man.", "Keep your head down around the docks.", "Shipments come and go. Best not to ask questions."]
		"nightclub_singer":
			return ["Well well, if it isn't the singing mobster.", "Buy a girl a drink?", "Your voice... it's wasted on violence."]
		_:
			return ["...", "Hmm.", "Watch yourself out there."]


# --- Cadillac Spawn ---

const CADILLAC_SCENE_PATH := "res://scenes/vehicles/cadillac.tscn"

func _spawn_cadillac() -> void:
	## Spawn a drivable Cadillac near the player's starting position.
	## Try loading the scene file first; fall back to code-based instantiation.
	var cadillac: CharacterBody2D = null
	
	if ResourceLoader.exists(CADILLAC_SCENE_PATH):
		var cadillac_scene := load(CADILLAC_SCENE_PATH) as PackedScene
		if cadillac_scene:
			cadillac = cadillac_scene.instantiate()
	
	if not cadillac:
		# Build the Cadillac from code (scene file may not be imported yet)
		cadillac = _create_cadillac_from_code()
	
	# Place it to the right of the player
	cadillac.global_position = player.global_position + Vector2(80, 0)
	cadillac.z_index = 1
	add_child(cadillac)


func _create_cadillac_from_code() -> CharacterBody2D:
	## Programmatically build a DrivableCadillac node tree.
	var car := DrivableCadillac.new()
	car.name = "DrivableCadillac"
	car.collision_layer = 2
	car.collision_mask = 4
	
	# Sprite
	var spr := Sprite2D.new()
	spr.name = "Sprite2D"
	var tex_path := "res://Assets/Decorations/parked_car.png"
	if ResourceLoader.exists(tex_path):
		spr.texture = load(tex_path) as Texture2D
	else:
		# Fallback: create a simple colored rectangle texture
		var img := Image.create(64, 32, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.2, 0.2, 0.6))
		spr.texture = ImageTexture.create_from_image(img)
	car.add_child(spr)
	
	# Body collision shape
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var rect := RectangleShape2D.new()
	rect.size = Vector2(64, 32)
	col_shape.shape = rect
	car.add_child(col_shape)
	
	# Interaction area (for player entry detection)
	var interact_area := Area2D.new()
	interact_area.name = "InteractionArea"
	interact_area.collision_layer = 0
	interact_area.collision_mask = 1  # Detect player (layer 1)
	car.add_child(interact_area)
	
	var interact_col := CollisionShape2D.new()
	var interact_shape := RectangleShape2D.new()
	interact_shape.size = Vector2(96, 48)  # Larger than car for easy entry
	interact_col.shape = interact_shape
	interact_area.add_child(interact_col)
	
	# Collision area (for lethal NPC contact)
	var kill_area := Area2D.new()
	kill_area.name = "CollisionArea"
	kill_area.collision_layer = 2
	kill_area.collision_mask = 4
	car.add_child(kill_area)
	
	var kill_col := CollisionShape2D.new()
	var kill_shape := RectangleShape2D.new()
	kill_shape.size = Vector2(64, 32)
	kill_col.shape = kill_shape
	kill_area.add_child(kill_col)
	
	# Exhaust particles (simple setup)
	var particles := GPUParticles2D.new()
	particles.name = "ExhaustParticles"
	particles.position = Vector2(-32, 0)
	particles.emitting = false
	particles.amount = 6
	particles.lifetime = 1.5
	car.add_child(particles)
	
	return car


# --- Dog Adoption ---

func _spawn_dog_if_adopted() -> void:
	## Spawn the dog companion if the player has already adopted it.
	# Guard: don't spawn if already exists
	var dog_nodes := get_tree().get_nodes_in_group("dog_companion")
	if dog_nodes.size() > 0:
		return  # Already spawned
	
	# Check save state via inventory - guard against null stats
	if not GameManager.player_stats:
		return
	if GameManager.player_stats.has_item("DogCollar"):
		var dog := _create_dog_companion()
		dog.is_adopted = true
		add_child(dog)


func _player_has_double_jump() -> bool:
	if GameManager.player_stats:
		return GameManager.player_stats.has_item("DoubleJump")
	return false


func _try_double_jump_purchase() -> bool:
	## Check if the player is near an NPC that sells DoubleJump and process purchase.
	## Returns true if a purchase interaction happened.
	if _player_has_double_jump():
		return false

	# Find nearby NPCs that sell double jump
	var npcs: Array[Node] = get_tree().get_nodes_in_group("npcs")
	for npc_node: Node in npcs:
		if not is_instance_valid(npc_node) or not npc_node is Node2D:
			continue
		var npc_2d: Node2D = npc_node as Node2D
		if not npc_2d.has_meta("sells_double_jump"):
			continue
		var dist := player.global_position.distance_to(npc_2d.global_position)
		if dist > 40.0:
			continue

		# Player is near a double jump seller — attempt purchase
		var price: int = npc_2d.get_meta("dj_price") as int
		var stats := GameManager.player_stats
		if not stats:
			return false

		if stats.cash >= price:
			# Purchase successful
			stats.cash -= price
			stats.add_item("DoubleJump")
			stats.stats_changed.emit()
			AudioManager.play_sfx("coin")
			# Show purchase confirmation
			_show_purchase_label(npc_2d.global_position, "Double Jump acquired!")
			# Update NPC dialogue
			if npc_2d.has_method("set"):
				npc_2d.set("dialogue_lines", ["You already got the double jump! Use it well."])
			return true
		else:
			# Not enough cash
			_show_purchase_label(npc_2d.global_position, "Need $%d! (Have $%d)" % [price, stats.cash])
			return true

	return false


func _show_purchase_label(pos: Vector2, text: String) -> void:
	## Show a floating text label at the given position.
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.z_index = 100
	label.global_position = pos + Vector2(-40, -24)
	add_child(label)

	var tween := create_tween()
	tween.tween_property(label, "position:y", label.position.y - 20, 0.5)
	tween.parallel().tween_interval(2.0)
	tween.tween_property(label, "modulate:a", 0.0, 0.5)
	tween.tween_callback(label.queue_free)


func _create_jimmy_tuba_kid(parent: Node2D, local_pos: Vector2) -> void:
	## Jimmy the Tuba Kid — always sells DoubleJump for $100.
	var npc := CharacterBody2D.new()
	npc.set_script(load("res://scripts/npc/npc_base.gd"))
	npc.name = "NPC_jimmy_tuba_kid"
	npc.position = local_pos
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.add_to_group("npcs")
	npc.set("npc_name", "Jimmy the Tuba Kid")
	npc.set("npc_id", "jimmy_tuba_kid")

	if _player_has_double_jump():
		npc.set("dialogue_lines", ["You already got the double jump! Use it well, man."])
	else:
		npc.set("dialogue_lines", ["Hey! I got a Double Jump for ya. $100. Press E again to buy!"])

	# Sprite — yellow/brass colored kid
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for x in range(3, 13):
		for y in range(5, 14):
			img.set_pixel(x, y, Color(0.7, 0.55, 0.1))
	for x in range(5, 11):
		for y in range(1, 6):
			img.set_pixel(x, y, Color(0.85, 0.7, 0.55))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 4
	npc.add_child(sprite)

	# Name label
	var label := Label.new()
	label.text = "Jimmy the Tuba Kid"
	label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	label.add_theme_font_size_override("font_size", 7)
	label.position = Vector2(-30, -14)
	label.z_index = 10
	npc.add_child(label)

	# Interaction area
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1
	npc.add_child(area)
	var area_col := CollisionShape2D.new()
	var area_shape := RectangleShape2D.new()
	area_shape.size = Vector2(32, 32)
	area_col.shape = area_shape
	area.add_child(area_col)

	# Purchase logic — override interaction to sell DoubleJump
	npc.set_meta("sells_double_jump", true)
	npc.set_meta("dj_price", 100)

	parent.add_child(npc)


func _create_double_jump_seller(parent: Node2D, local_pos: Vector2, npc_id: String) -> void:
	## A random wandering merchant who sells DoubleJump for $150.
	if _player_has_double_jump():
		return

	var npc := CharacterBody2D.new()
	npc.set_script(load("res://scripts/npc/npc_base.gd"))
	npc.name = "NPC_" + npc_id
	npc.position = local_pos
	npc.collision_layer = 0
	npc.collision_mask = 0
	npc.add_to_group("npcs")
	npc.set("npc_name", "Wandering Merchant")
	npc.set("npc_id", npc_id)
	npc.set("dialogue_lines", ["Psst... I got a Double Jump. $150. Press E again to buy."])

	# Sprite — purple merchant
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for x in range(3, 13):
		for y in range(5, 14):
			img.set_pixel(x, y, Color(0.4, 0.2, 0.5))
	for x in range(5, 11):
		for y in range(1, 6):
			img.set_pixel(x, y, Color(0.85, 0.7, 0.55))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 4
	npc.add_child(sprite)

	# Name label
	var label := Label.new()
	label.text = "Wandering Merchant"
	label.add_theme_color_override("font_color", Color(0.8, 0.5, 1.0))
	label.add_theme_font_size_override("font_size", 7)
	label.position = Vector2(-30, -14)
	label.z_index = 10
	npc.add_child(label)

	# Interaction area
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1
	npc.add_child(area)
	var area_col := CollisionShape2D.new()
	var area_shape := RectangleShape2D.new()
	area_shape.size = Vector2(32, 32)
	area_col.shape = area_shape
	area.add_child(area_col)

	# Purchase logic
	npc.set_meta("sells_double_jump", true)
	npc.set_meta("dj_price", 150)

	parent.add_child(npc)


func _create_bandit_patrol(parent: Node2D, local_pos: Vector2) -> void:
	## Create a visible bandit NPC that patrols back and forth on the overworld.
	var bandit := OverworldPatrol.new()
	bandit.name = "BanditPatrol"
	bandit.position = local_pos
	bandit.patrol_speed = randf_range(20.0, 40.0)
	bandit.patrol_distance = randf_range(40.0, 80.0)
	bandit.collision_layer = 2  # Enemy layer
	bandit.collision_mask = 1   # Detect player
	bandit.add_to_group("enemies")
	
	# Bandit sprite — load from Assets/NPCs/
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var bandit_tex_path := "res://Assets/NPCs/npc_bandit_patrol.png"
	if ResourceLoader.exists(bandit_tex_path):
		sprite.texture = load(bandit_tex_path) as Texture2D
	else:
		var img := Image.create(12, 14, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.7, 0.15, 0.1))
		sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 3
	bandit.add_child(sprite)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 12)
	col_shape.shape = shape
	bandit.add_child(col_shape)
	
	# "!" threat indicator above head
	var indicator := Label.new()
	indicator.text = "!"
	indicator.add_theme_color_override("font_color", Color(1.0, 0.2, 0.1))
	indicator.add_theme_font_size_override("font_size", 10)
	indicator.position = Vector2(-3, -14)
	indicator.z_index = 10
	bandit.add_child(indicator)
	
	parent.add_child(bandit)


func _create_stray_dog(parent: Node2D, local_pos: Vector2) -> void:
	## Create the stray dog at the given position with idle bob animation and "!" indicator.
	# Don't spawn if already adopted
	if GameManager.player_stats and GameManager.player_stats.has_item("DogCollar"):
		return
	
	var dog_node := CharacterBody2D.new()
	dog_node.name = "StrayDog"
	dog_node.position = local_pos
	dog_node.collision_layer = 0
	dog_node.collision_mask = 0
	dog_node.add_to_group("stray_dog")
	
	# Stray dog sprite — load from Assets/Dogs/
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var stray_tex_path := "res://Assets/Dogs/dog_stray.png"
	if ResourceLoader.exists(stray_tex_path):
		sprite.texture = load(stray_tex_path) as Texture2D
	else:
		var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.55, 0.35, 0.15))
		sprite.texture = ImageTexture.create_from_image(img)
	dog_node.add_child(sprite)
	
	# "!" attention indicator above the dog
	var indicator := Label.new()
	indicator.name = "AttentionIndicator"
	indicator.text = "!"
	indicator.add_theme_color_override("font_color", Color(1.0, 0.9, 0.0))
	indicator.add_theme_font_size_override("font_size", 12)
	indicator.position = Vector2(-3, -18)
	indicator.z_index = 5
	dog_node.add_child(indicator)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, 8)
	col_shape.shape = shape
	dog_node.add_child(col_shape)
	
	# Interaction area (Area2D with CircleShape2D radius 16)
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1  # Detect player
	dog_node.add_child(area)
	
	var area_col := CollisionShape2D.new()
	var area_shape := CircleShape2D.new()
	area_shape.radius = 16.0
	area_col.shape = area_shape
	area.add_child(area_col)
	
	# Connect interaction signal
	area.body_entered.connect(_on_stray_dog_player_near.bind(dog_node))
	area.body_exited.connect(_on_stray_dog_player_left.bind(dog_node))
	
	# Idle bob animation via script
	var bob_script := GDScript.new()
	bob_script.source_code = '
extends CharacterBody2D

var _bob_time := 0.0
var _base_y := 0.0
var _initialized := false

func _process(delta: float) -> void:
	if not _initialized:
		_base_y = position.y
		_initialized = true
	_bob_time += delta * 3.0
	position.y = _base_y + sin(_bob_time) * 2.0
'
	bob_script.reload()
	dog_node.set_script(bob_script)
	
	parent.add_child(dog_node)


func _on_stray_dog_player_near(body: Node2D, dog_node: Node2D) -> void:
	if body.is_in_group("player"):
		body.set_meta("nearby_stray_dog", dog_node)


func _on_stray_dog_player_left(body: Node2D, dog_node: Node2D) -> void:
	if body.is_in_group("player"):
		if body.has_meta("nearby_stray_dog"):
			body.remove_meta("nearby_stray_dog")


func _create_dog_companion() -> DogCompanion:
	## Build a DogCompanion node programmatically with sprite and collision.
	var dog := DogCompanion.new()
	dog.name = "DogCompanion"
	dog.collision_layer = 0
	dog.collision_mask = 0
	
	# Sprite (small brown dog, 8x8)
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	var companion_tex_path := "res://Assets/Dogs/dog_companion.png"
	if ResourceLoader.exists(companion_tex_path):
		sprite.texture = load(companion_tex_path) as Texture2D
	else:
		var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
		img.fill(Color(0.55, 0.35, 0.15))
		sprite.texture = ImageTexture.create_from_image(img)
	dog.add_child(sprite)
	
	# Collision shape
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(8, 8)
	col_shape.shape = shape
	dog.add_child(col_shape)
	
	# Position near player
	dog.position = player.position + Vector2(32, 0)
	
	return dog


func _start_bandit_encounter(bandit: Node2D) -> void:
	## Initiate a road bandit encounter. Store context and transition to the encounter scene.
	# Store the current screen's threat level for enemy scaling
	var threat := BanditInvasion.get_poi_threat(current_screen.x, current_screen.y)
	var threat_int := maxi(1, int(threat))
	GameManager.set_meta("bandit_encounter_threat", threat_int)
	GameManager.set_meta("bandit_encounter_col", current_screen.x)
	GameManager.set_meta("bandit_encounter_row", current_screen.y)
	
	# Save player position so they return to the same spot
	# Use a dedicated key that won't be overwritten by SaveManager.load_game()
	GameManager.set_meta("saved_overworld_position", player.position)
	GameManager.set_meta("saved_overworld_cell", current_screen)
	GameManager.set_meta("returning_from_encounter", true)
	
	# Remove the bandit from the overworld
	player.remove_meta("nearby_bandit")
	bandit.queue_free()
	
	# Transition to encounter
	GameManager.change_scene.call_deferred(GameConfig.SCENE_BANDIT_ENCOUNTER)


func _adopt_stray_dog(stray_dog: Node2D) -> void:
	## Adopt the stray dog: create companion, remove stray, play sfx.
	# Guard against double-adoption
	if get_tree().get_nodes_in_group("dog_companion").size() > 0:
		return
	
	# Create the DogCompanion
	var dog := _create_dog_companion()
	dog.is_adopted = true
	dog.position = stray_dog.global_position
	add_child(dog)
	dog.adopt_dog()
	
	# Add DogCollar to inventory to persist adoption
	if GameManager.player_stats:
		GameManager.player_stats.add_item("DogCollar")
	
	# Remove the stray dog
	player.remove_meta("nearby_stray_dog")
	stray_dog.queue_free()
	
	# Play bark sfx
	AudioManager.play_sfx("dogBark")


func _spawn_overworld_items(parent: Node2D, col: int, row: int) -> void:
	var items_list := _get_all_items_data()
	var collected_list = GameManager.collected_overworld_items
	var grid_w := grid.GRID_WIDTH
	var grid_h := grid.GRID_HEIGHT
	var total_screens := grid_w * grid_h
	
	for i in range(items_list.size()):
		# Hash-based distribution: assign each item to a screen deterministically
		var screen_idx := (hash("item_%d" % (i + 1)) % total_screens + total_screens) % total_screens
		var item_col := screen_idx % grid_w
		var item_row := screen_idx / grid_w
		
		if item_col != col or item_row != row:
			continue
			
		var item_id := "item_%d" % (i + 1)
		if item_id in collected_list:
			continue
			
		var data: Array = items_list[i]
		var item_name: String = data[0]
		var effect_type: String = data[1]
		var effect_value: int = data[2]
		var color_str: String = data[3]
		
		# Use hash-based position within the screen for even spread
		var pos_rng := RandomNumberGenerator.new()
		pos_rng.seed = hash("item_pos_%d" % (i + 1))
		var local_x := pos_rng.randf_range(100.0, 2460.0)
		var local_y := pos_rng.randf_range(50.0, 430.0)
		
		# Avoid the horizontal road band
		if local_y >= 200.0 and local_y <= 280.0:
			local_y += 100.0
			
		# Avoid vertical road intersections
		for rx in [640.0, 1280.0, 1920.0]:
			if local_x >= rx - 40.0 and local_x <= rx + 40.0:
				local_x += 80.0
				
		local_x = clampf(local_x, 40.0, 2520.0)
		local_y = clampf(local_y, 40.0, 440.0)
		
		var OverworldItemScript = load("res://scripts/overworld/overworld_item.gd")
		var item = Area2D.new()
		item.set_script(OverworldItemScript)
		item.name = "OverworldItem_" + item_id
		item.item_id = item_id
		item.item_name = item_name
		item.effect_type = effect_type
		item.effect_value = effect_value
		item.color = Color.from_string(color_str, Color.WHITE)
		item.position = Vector2(local_x, local_y)
		item.collected.connect(_on_overworld_item_collected)
		
		parent.add_child(item)


func _on_overworld_item_collected(item_id: String) -> void:
	if item_id not in GameManager.collected_overworld_items:
		GameManager.collected_overworld_items.append(item_id)
		if item_id == "item_100":
			var stats := GameManager.player_stats
			if stats:
				stats.increase_max_ammo(3)
		SaveManager.save_game()


func _get_all_items_data() -> Array:
	return [
		["Luciano's Gold Cufflinks", "MAX_LIFE", 1, "#FFE700"],
		["Heavy Brass Knuckles", "MAX_LIFE", 1, "#A0A0A0"],
		["Silk Fedora", "XP", 50, "#D0D0D0"],
		["Monogrammed Cigar Case", "MAX_AMMO", 2, "#906040"],
		["Double-Breasted Vest", "MAX_LIFE", 1, "#303030"],
		["Pocket Watch of the Don", "XP", 100, "#FFE700"],
		["Polished Leather Oxfords", "MAX_LIFE", 1, "#503020"],
		["Silver Tie Clip", "CASH", 30, "#E0E0E0"],
		["Engraved Mob Ring", "MAX_LIFE", 1, "#FFE700"],
		["Lucrative Ledger", "CASH", 250, "#50C050"],
		["Vintage Bootlegger Flask", "HEAL", 5, "#D06030"],
		["Felt Trilby", "XP", 40, "#705040"],
		["Gold-Plated Fountain Pen", "CASH", 50, "#FFE700"],
		["Black Onyx Pinky Ring", "MAX_AMMO", 1, "#202020"],
		["Velvet Pocket Square", "CASH", 10, "#E02020"],
		["Steel Money Clip", "CASH", 75, "#C0C0C0"],
		["Ivory Cigar Cutter", "MAX_AMMO", 1, "#FFFFF0"],
		["Hand-Tailored Suspenders", "MAX_LIFE", 1, "#404040"],
		["Polishing Cloth", "XP", 15, "#C0C0D0"],
		["Lucky Poker Chip", "TICKETS", 1, "#E02020"],
		["Lucky Shiny Penny", "CASH", 1, "#D08030"],
		["Rusty Iron Spike", "XP", 5, "#706050"],
		["Discarded Newspaper", "XP", 10, "#E0E0E0"],
		["Empty Soda Can", "CASH", 2, "#30A0E0"],
		["Tattered Playing Card", "XP", 10, "#A0A0A0"],
		["Lost Car Key", "CASH", 15, "#808080"],
		["Broken Pocket Mirror", "XP", 10, "#F0F0F0"],
		["Shiny Soda Tab", "XP", 2, "#D0D0D0"],
		["Cracked Marble", "XP", 5, "#30D0E0"],
		["Discarded Matchbook", "XP", 5, "#D04020"],
		["Bent Paperclip", "XP", 2, "#909090"],
		["Faded Movie Ticket", "TICKETS", 1, "#E04040"],
		["Old Shoe Sole", "XP", 5, "#504030"],
		["Dull Pocketknife", "XP", 10, "#808080"],
		["Loose Copper Wire", "CASH", 5, "#D07040"],
		["Stubby Pencil", "XP", 2, "#E0C030"],
		["Soiled Bandage", "HEAL", 1, "#FFE0D0"],
		["Scrap Sheet Music", "XP", 25, "#FFFFF0"],
		["Rusty Washer", "XP", 2, "#605040"],
		["Lost Brass Button", "XP", 10, "#D0B030"],
		["Gothic Gargoyle Shard", "MAX_LIFE", 1, "#808085"],
		["Mysterious Obsidian Rune", "XP", 100, "#202025"],
		["Vial of Holy Water", "HEAL", 10, "#80C0FF"],
		["Aromatic Sage Bundle", "XP", 20, "#80A080"],
		["Polished Jade Beetle", "MAX_AMMO", 1, "#30A050"],
		["Engraved Silver Crucifix", "MAX_LIFE", 1, "#D0D0D8"],
		["Strange Tarot Deck", "XP", 50, "#B040B0"],
		["Creepy Porcelain Doll Eye", "XP", 10, "#F0F0FF"],
		["Incense Burner", "XP", 30, "#C080FF"],
		["Ancient Key Replica", "TICKETS", 1, "#C0A040"],
		["Stained Glass Fragment", "XP", 15, "#E03030"],
		["Small Gargoyle Figurine", "MAX_LIFE", 1, "#707070"],
		["Dried Rosebud", "XP", 10, "#A04050"],
		["Bizarre Metal Pentagram", "XP", 50, "#404048"],
		["Velvet Box of Sage", "XP", 25, "#508050"],
		["Carved Bone Dice", "CASH", 10, "#FFFFF0"],
		["Mystic Rune Stone", "XP", 40, "#30D0FF"],
		["Tiny Silver Bell", "XP", 15, "#E0E0FF"],
		["Old Leather Grimoire", "XP", 150, "#604030"],
		["Feather of a Watcher", "XP", 20, "#C0E0FF"],
		["Encrypted Floppy Disk", "XP", 100, "#404040"],
		["Copper Coil", "CASH", 10, "#C07030"],
		["Glass Vacuum Tube", "XP", 20, "#E0A040"],
		["Lithium Battery Cell", "AMMO", 5, "#30A0FF"],
		["Stripped Circuit Board", "CASH", 30, "#308030"],
		["Prototype Diode", "XP", 25, "#E02080"],
		["Magnetic Storage Tape", "XP", 40, "#505050"],
		["Glowing Green Resistor", "MAX_AMMO", 1, "#30FF30"],
		["Heavy Iron Magnet", "XP", 10, "#707070"],
		["Soldering Iron", "CASH", 15, "#A0A0B0"],
		["Plexiglass Lens", "XP", 20, "#C0E0FF"],
		["Laser Diode", "MAX_AMMO", 1, "#FF2020"],
		["Silicon Wafer Piece", "CASH", 50, "#607060"],
		["Alloy Gear Wheel", "XP", 15, "#808080"],
		["Pneumatic Valve", "CASH", 20, "#8080B0"],
		["Coaxial Cable", "XP", 10, "#505050"],
		["Tiny LCD Display", "XP", 35, "#30D030"],
		["Transistor Array", "XP", 20, "#E08030"],
		["High-Capacity Capacitor", "MAX_AMMO", 2, "#4080D0"],
		["Handheld Multimeter", "CASH", 40, "#E0E030"],
		["Stale Glazed Donut", "HEAL", 3, "#FFE0B0"],
		["Expensive VSOP Brandy", "MAX_LIFE", 1, "#C06030"],
		["Hand-Rolled Cuban Cigar", "XP", 50, "#604030"],
		["Box of Gourmet Chocolates", "HEAL", 8, "#503020"],
		["Aged Cheddar Wedge", "HEAL", 4, "#FFD030"],
		["Sparkling Champagne Bottle", "MAX_LIFE", 1, "#FFFFF0"],
		["Can of Premium Sardines", "HEAL", 5, "#A0B0B0"],
		["Jar of Pickled Eggs", "HEAL", 6, "#FFFFE0"],
		["Gourmet Coffee Beans", "XP", 20, "#402010"],
		["Felt-Wrapped Chocolate Bar", "HEAL", 5, "#302010"],
		["Spiced Beef Jerky", "HEAL", 4, "#502010"],
		["Vintage Port Wine", "MAX_LIFE", 1, "#802030"],
		["Fresh Red Apple", "HEAL", 3, "#FF3030"],
		["Crusty Sourdough Roll", "HEAL", 3, "#FFE0B0"],
		["Tin of Mint Drops", "XP", 10, "#E0E0FF"],
		["Rare Honey Jar", "HEAL", 7, "#FFE040"],
		["Smoked Salmon Slice", "HEAL", 5, "#FF8060"],
		["Artisan Cheese Wheel", "MAX_LIFE", 1, "#FFD060"],
		["Luxury Caviar Tin", "CASH", 100, "#202020"],
		["The Golden Wedding Cake", "MAX_LIFE", 3, "#FFE700"]
	]


func _spawn_overworld_abilities(parent: Node2D, col: int, row: int) -> void:
	var stats := GameManager.player_stats
	if not stats:
		return
		
	var abilities_list := _get_all_abilities_data()
	var grid_w := grid.GRID_WIDTH
	var grid_h := grid.GRID_HEIGHT
	var total_screens := grid_w * grid_h
	
	for i in range(abilities_list.size()):
		# Hash-based distribution: use a different salt from items
		var screen_idx := (hash("ability_%d" % (i + 1)) % total_screens + total_screens) % total_screens
		var ab_col := screen_idx % grid_w
		var ab_row := screen_idx / grid_w
		
		if ab_col != col or ab_row != row:
			continue
			
		var ability_id := "ability_%d" % (i + 1)
		# Check if already acquired
		if stats.has_ability(ability_id):
			continue
			
		var data: Array = abilities_list[i]
		var ab_name: String = data[0]
		var discipline: String = data[1]
		var effect_type: String = data[2]
		var effect_value: int = data[3]
		var color_str: String = data[4]
		
		# Hash-based position within the screen
		var pos_rng := RandomNumberGenerator.new()
		pos_rng.seed = hash("ability_pos_%d" % (i + 1))
		var local_x := pos_rng.randf_range(120.0, 2440.0)
		var local_y := pos_rng.randf_range(60.0, 420.0)
		
		# Avoid the horizontal road band
		if local_y >= 200.0 and local_y <= 280.0:
			local_y += 100.0
			
		# Avoid vertical road intersections
		for rx in [640.0, 1280.0, 1920.0]:
			if local_x >= rx - 40.0 and local_x <= rx + 40.0:
				local_x += 80.0
				
		local_x = clampf(local_x, 60.0, 2500.0)
		local_y = clampf(local_y, 60.0, 420.0)
		
		var OverworldAbilityScript = load("res://scripts/overworld/overworld_ability.gd")
		var ability_node = Area2D.new()
		ability_node.set_script(OverworldAbilityScript)
		ability_node.name = "OverworldAbility_" + ability_id
		ability_node.ability_id = ability_id
		ability_node.ability_name = ab_name
		ability_node.discipline = discipline
		ability_node.effect_type = effect_type
		ability_node.effect_value = effect_value
		ability_node.color = Color.from_string(color_str, Color.WHITE)
		ability_node.position = Vector2(local_x, local_y)
		ability_node.collected.connect(_on_overworld_ability_collected)
		
		parent.add_child(ability_node)


func _on_overworld_ability_collected(ability_id: String) -> void:
	SaveManager.save_game()


func _get_all_abilities_data() -> Array:
	return [
		# Category 1: Mobster Cunning (Abilities 1-20, Red "#FF3333")
		["Brass Knuckle Polish", "Mobster Cunning", "XP", 25, "#FF3333"],
		["Weighted Handwraps", "Mobster Cunning", "XP", 40, "#FF3333"],
		["Street-Fighter Stance", "Mobster Cunning", "XP", 30, "#FF3333"],
		["Cheap Shot", "Mobster Cunning", "XP", 50, "#FF3333"],
		["Sucker Punch", "Mobster Cunning", "XP", 45, "#FF3333"],
		["Lead Blackjack", "Mobster Cunning", "XP", 35, "#FF3333"],
		["Shakedown Reflex", "Mobster Cunning", "CASH", 50, "#FF3333"],
		["Intimidating Stare", "Mobster Cunning", "XP", 40, "#FF3333"],
		["Brawler's Counter", "Mobster Cunning", "XP", 35, "#FF3333"],
		["Iron Fists", "Mobster Cunning", "XP", 60, "#FF3333"],
		["Alleyway Sweep", "Mobster Cunning", "XP", 40, "#FF3333"],
		["Gut Punch", "Mobster Cunning", "XP", 45, "#FF3333"],
		["Switchblade Flick", "Mobster Cunning", "XP", 50, "#FF3333"],
		["Heavy Blackjack", "Mobster Cunning", "XP", 75, "#FF3333"],
		["Furious Flurry", "Mobster Cunning", "XP", 50, "#FF3333"],
		["Mean Street Sweep", "Mobster Cunning", "XP", 40, "#FF3333"],
		["Brass Knuckle Spike", "Mobster Cunning", "XP", 45, "#FF3333"],
		["Underboss Grasp", "Mobster Cunning", "XP", 50, "#FF3333"],
		["Cruel Intention", "Mobster Cunning", "XP", 45, "#FF3333"],
		["Vendetta Focus", "Mobster Cunning", "XP", 150, "#FF3333"],

		# Category 2: Athletic Prowess (Abilities 21-40, Green "#33FF33")
		["Asphalt Sprint", "Athletic Prowess", "XP", 25, "#33FF33"],
		["High-Top Spring", "Athletic Prowess", "XP", 35, "#33FF33"],
		["Cathedral Climb", "Athletic Prowess", "XP", 30, "#33FF33"],
		["Featherweight Step", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Backdash Breeze", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Aero Glide", "Athletic Prowess", "XP", 35, "#33FF33"],
		["Ledge Grabber", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Sprint-Jump Momentum", "Athletic Prowess", "XP", 35, "#33FF33"],
		["Quick Step", "Athletic Prowess", "XP", 30, "#33FF33"],
		["Lightfoot Dash", "Athletic Prowess", "XP", 35, "#33FF33"],
		["Wall Push", "Athletic Prowess", "XP", 50, "#33FF33"],
		["Rooftop Leaper", "Athletic Prowess", "XP", 45, "#33FF33"],
		["Slippery Escape", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Double Jump Booster", "Athletic Prowess", "XP", 45, "#33FF33"],
		["Black Ice Traveler", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Gravity Defier", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Transit Hustle", "Athletic Prowess", "XP", 50, "#33FF33"],
		["Lithe Silhouette", "Athletic Prowess", "XP", 40, "#33FF33"],
		["Air Dash", "Athletic Prowess", "XP", 75, "#33FF33"],
		["Infinite Wings", "Athletic Prowess", "XP", 100, "#33FF33"],

		# Category 3: Iron Will (Abilities 41-60, Blue "#3377FF")
		["Thick Overcoat", "Iron Will", "MAX_LIFE", 1, "#3377FF"],
		["Tuxedo Lining", "Iron Will", "XP", 50, "#3377FF"],
		["Street Tonic", "Iron Will", "HEAL", 5, "#3377FF"],
		["Adrenaline Rush", "Iron Will", "XP", 40, "#3377FF"],
		["Tenacity", "Iron Will", "XP", 35, "#3377FF"],
		["Endure Pain", "Iron Will", "XP", 40, "#3377FF"],
		["Steel Plate", "Iron Will", "MAX_LIFE", 1, "#3377FF"],
		["Regenerator", "Iron Will", "HEAL", 10, "#3377FF"],
		["Sober Focus", "Iron Will", "XP", 35, "#3377FF"],
		["Second Wind", "Iron Will", "XP", 60, "#3377FF"],
		["Vigor", "Iron Will", "MAX_LIFE", 1, "#3377FF"],
		["Hardened Shell", "Iron Will", "XP", 35, "#3377FF"],
		["Healthy Appetite", "Iron Will", "HEAL", 8, "#3377FF"],
		["Solid Bone", "Iron Will", "XP", 40, "#3377FF"],
		["Will to Survive", "Iron Will", "MAX_LIFE", 2, "#3377FF"],
		["Rejuvenating Sleep", "Iron Will", "HEAL", 5, "#3377FF"],
		["Stone Guardian", "Iron Will", "XP", 50, "#3377FF"],
		["Toxic Immunity", "Iron Will", "XP", 60, "#3377FF"],
		["Unstoppable Force", "Iron Will", "XP", 80, "#3377FF"],
		["Immortal Mobster", "Iron Will", "MAX_LIFE", 3, "#3377FF"],

		# Category 4: Street Smart (Abilities 61-80, Gold "#FFE700")
		["Penny Pincher", "Street Smart", "CASH", 50, "#FFE700"],
		["Street Scholar", "Street Smart", "XP", 75, "#FFE700"],
		["Tuba Kid's Bargain", "Street Smart", "CASH", 100, "#FFE700"],
		["Magnetized Pocket", "Street Smart", "XP", 40, "#FFE700"],
		["Finder's Luck", "Street Smart", "XP", 45, "#FFE700"],
		["High Roller", "Street Smart", "CASH", 150, "#FFE700"],
		["Smart Spending", "Street Smart", "TICKETS", 1, "#FFE700"],
		["Syndicate Tax", "Street Smart", "CASH", 120, "#FFE700"],
		["Wisdom of the Streets", "Street Smart", "XP", 100, "#FFE700"],
		["Quick Recovery", "Street Smart", "XP", 40, "#FFE700"],
		["Pawn Shop Favor", "Street Smart", "CASH", 200, "#FFE700"],
		["Lucky Find", "Street Smart", "TICKETS", 2, "#FFE700"],
		["Fast Learner", "Street Smart", "XP", 150, "#FFE700"],
		["Cash Flow", "Street Smart", "CASH", 250, "#FFE700"],
		["Bribe Fund", "Street Smart", "XP", 120, "#FFE700"],
		["Scavenger", "Street Smart", "MAX_AMMO", 5, "#FFE700"],
		["Golden Touch", "Street Smart", "CASH", 350, "#FFE700"],
		["Master Collector", "Street Smart", "XP", 100, "#FFE700"],
		["Godfather's Treasury", "Street Smart", "CASH", 500, "#FFE700"],
		["Emperor of the City", "Street Smart", "XP", 250, "#FFE700"],

		# Category 5: Operatic Harmony (Abilities 81-100, Purple "#CC33FF")
		["Vocal Warmup", "Operatic Harmony", "XP", 25, "#CC33FF"],
		["Scream Extension", "Operatic Harmony", "XP", 30, "#CC33FF"],
		["Resonant Chamber", "Operatic Harmony", "XP", 35, "#CC33FF"],
		["Soprano Echo", "Operatic Harmony", "XP", 40, "#CC33FF"],
		["Stunning Shiver", "Operatic Harmony", "XP", 45, "#CC33FF"],
		["Deep Diaphragm", "Operatic Harmony", "XP", 50, "#CC33FF"],
		["Acoustic Shock", "Operatic Harmony", "XP", 40, "#CC33FF"],
		["Tenor Blast", "Operatic Harmony", "XP", 60, "#CC33FF"],
		["Vocal Stamina", "Operatic Harmony", "XP", 55, "#CC33FF"],
		["Melodic Wave", "Operatic Harmony", "XP", 50, "#CC33FF"],
		["Baritone Boom", "Operatic Harmony", "XP", 60, "#CC33FF"],
		["Operatic Crescendo", "Operatic Harmony", "XP", 75, "#CC33FF"],
		["Sonic Shield", "Operatic Harmony", "XP", 60, "#CC33FF"],
		["Aria of Peace", "Operatic Harmony", "HEAL", 5, "#CC33FF"],
		["Vibrato Pulse", "Operatic Harmony", "XP", 70, "#CC33FF"],
		["Symphonic Blast", "Operatic Harmony", "XP", 120, "#CC33FF"],
		["Chorus of the Damned", "Operatic Harmony", "XP", 100, "#CC33FF"],
		["Prima Donna", "Operatic Harmony", "XP", 150, "#CC33FF"],
		["Grand Finale", "Operatic Harmony", "XP", 250, "#CC33FF"]
	]


func _spawn_defensive_items(parent: Node2D, col: int, row: int) -> void:
	var items_list := _get_defensive_items_data()
	var collected_list = GameManager.collected_defensive_items
	var grid_w := grid.GRID_WIDTH
	var grid_h := grid.GRID_HEIGHT
	var total_screens := grid_w * grid_h
	
	for i in range(items_list.size()):
		# Hash-based distribution with unique salt for defensive items
		var screen_idx := (hash("def_%d" % (i + 1)) % total_screens + total_screens) % total_screens
		var item_col := screen_idx % grid_w
		var item_row := screen_idx / grid_w
		
		if item_col != col or item_row != row:
			continue
			
		var item_id := "def_%d" % (i + 1)
		var actual_inventory_id := item_id
		if i == 99:
			actual_inventory_id = "DoomsdayMusicBox"
			
		if item_id in collected_list:
			continue
			
		var data: Array = items_list[i]
		var item_name: String = data[0]
		var effect_type: String = data[1]
		var effect_value: int = data[2]
		var color_str: String = data[3]
		
		# Hash-based position within the screen
		var pos_rng := RandomNumberGenerator.new()
		pos_rng.seed = hash("def_pos_%d" % (i + 1))
		var local_x := pos_rng.randf_range(140.0, 2420.0)
		var local_y := pos_rng.randf_range(70.0, 410.0)
		
		# Avoid the horizontal road band
		if local_y >= 200.0 and local_y <= 280.0:
			local_y += 100.0
			
		# Avoid vertical road intersections
		for rx in [640.0, 1280.0, 1920.0]:
			if local_x >= rx - 40.0 and local_x <= rx + 40.0:
				local_x += 80.0
				
		local_x = clampf(local_x, 40.0, 2520.0)
		local_y = clampf(local_y, 40.0, 440.0)
		
		var OverworldItemScript = load("res://scripts/overworld/overworld_item.gd")
		var item = Area2D.new()
		item.set_script(OverworldItemScript)
		item.name = "DefensiveItem_" + item_id
		item.item_id = actual_inventory_id
		item.item_name = item_name
		item.effect_type = effect_type
		item.effect_value = effect_value
		item.color = Color.from_string(color_str, Color.WHITE)
		item.position = Vector2(local_x, local_y)
		item.collected.connect(func(_id): _on_defensive_item_collected(item_id))
		
		parent.add_child(item)


func _on_defensive_item_collected(item_id: String) -> void:
	if item_id not in GameManager.collected_defensive_items:
		GameManager.collected_defensive_items.append(item_id)
		SaveManager.save_game()


func _get_defensive_items_data() -> Array:
	return [
		["Tweed Trenchcoat", "DEFENSE", 1, "#CCFFFF"],
		["Leather Elbow Pads", "DEFENSE", 1, "#CCFFFF"],
		["Padded Suspenders", "DEFENSE", 1, "#CCFFFF"],
		["Steel-Toed Oxfords", "DEFENSE", 1, "#CCFFFF"],
		["Reinforced Collar Pins", "DEFENSE", 1, "#CCFFFF"],
		["Starch-Stiffened Shirt", "DEFENSE", 1, "#CCFFFF"],
		["Felt Hat Liner", "DEFENSE", 1, "#CCFFFF"],
		["Thick Woolen Socks", "DEFENSE", 1, "#CCFFFF"],
		["Leather Driving Gloves", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Brass Belt Buckle", "DEFENSE", 1, "#CCFFFF"],
		["Luciano's Old Badge", "DEFENSE", 1, "#CCFFFF"],
		["Pawn Shop Pocket Bible", "DEFENSE", 1, "#CCFFFF"],
		["Sturdy Metal Shoehorn", "DEFENSE", 1, "#CCFFFF"],
		["Laminated Ledger Folder", "DEFENSE", 1, "#CCFFFF"],
		["Wool Fedora Cover", "DEFENSE", 1, "#CCFFFF"],
		["Thick Double-Fold Wallet", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Silver Flask", "DEFENSE", 1, "#CCFFFF"],
		["Reinforced Tailor Tape", "DEFENSE", 1, "#CCFFFF"],
		["Industrial Safety Goggles", "DEFENSE", 1, "#CCFFFF"],
		["Canvas Courier Bag", "DEFENSE", 1, "#CCFFFF"],
		["Rubber Sole Inserts", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Iron Keyring", "DEFENSE", 1, "#CCFFFF"],
		["Thick Silk Scarf", "DEFENSE", 1, "#CCFFFF"],
		["Hardcover Account Book", "DEFENSE", 1, "#CCFFFF"],
		["Steel Cigar Tube", "DEFENSE", 1, "#CCFFFF"],
		["Double-Stitched Lapel", "DEFENSE", 1, "#CCFFFF"],
		["Braided Leather Cord", "DEFENSE", 1, "#CCFFFF"],
		["Asbestos Oven Mitt", "DEFENSE", 1, "#CCFFFF"],
		["Pewter Pocket Watch", "DEFENSE", 1, "#CCFFFF"],
		["Thick Corduroy Trousers", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Cast-Iron Skillet", "DEFENSE", 1, "#CCFFFF"],
		["Tailor's Scissors", "DEFENSE", 1, "#CCFFFF"],
		["Thick Leather Belt", "DEFENSE", 1, "#CCFFFF"],
		["Brass Key Organizer", "DEFENSE", 1, "#CCFFFF"],
		["Double-Woven Silk Vest", "DEFENSE", 1, "#CCFFFF"],
		["Steel Money Clip Shield", "DEFENSE", 1, "#CCFFFF"],
		["Padded Bowtie", "DEFENSE", 1, "#CCFFFF"],
		["Silver Pocket Mirror", "DEFENSE", 1, "#CCFFFF"],
		["Durable Utility Sheath", "DEFENSE", 1, "#CCFFFF"],
		["Tattooist's Apron", "DEFENSE", 1, "#CCFFFF"],
		["Lodge Cabin Map Case", "DEFENSE", 1, "#CCFFFF"],
		["Wrapped Copper Band", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Brass knuckles Plate", "DEFENSE", 1, "#CCFFFF"],
		["Canvas Boot Gaiters", "DEFENSE", 1, "#CCFFFF"],
		["Laminated Identity Card", "DEFENSE", 1, "#CCFFFF"],
		["Welder's Spark Guard", "DEFENSE", 1, "#CCFFFF"],
		["Steel Pocket Combs", "DEFENSE", 1, "#CCFFFF"],
		["Insulated Wire Spool", "DEFENSE", 1, "#CCFFFF"],
		["Thick Woolen Cloak", "DEFENSE", 1, "#CCFFFF"],
		["Padded Suit Shoulders", "DEFENSE", 1, "#CCFFFF"],
		["Copper Coin Stack", "DEFENSE", 1, "#CCFFFF"],
		["Hardwood Cane Shaft", "DEFENSE", 1, "#CCFFFF"],
		["Brass Inkwell", "DEFENSE", 1, "#CCFFFF"],
		["Double-Lined Felt Gloves", "DEFENSE", 1, "#CCFFFF"],
		["Welded Chain Necklace", "DEFENSE", 1, "#CCFFFF"],
		["Scrapyard Steel Plate", "DEFENSE", 1, "#CCFFFF"],
		["Thick Denim Jacket", "DEFENSE", 1, "#CCFFFF"],
		["Leather Tool Roll", "DEFENSE", 1, "#CCFFFF"],
		["Tin Cigar Box", "DEFENSE", 1, "#CCFFFF"],
		["Plumber's Pipe Clamp", "DEFENSE", 1, "#CCFFFF"],
		["Laminated Theater Ticket", "DEFENSE", 1, "#CCFFFF"],
		["Canvas Belt Pouch", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Lead Weight", "DEFENSE", 1, "#CCFFFF"],
		["Stiff Leather Notepad", "DEFENSE", 1, "#CCFFFF"],
		["Duct Tape Wrap", "DEFENSE", 1, "#CCFFFF"],
		["Rubberized Apron", "DEFENSE", 1, "#CCFFFF"],
		["Thick Brass Armlet", "DEFENSE", 1, "#CCFFFF"],
		["Silver Cigarette Case", "DEFENSE", 1, "#CCFFFF"],
		["Steel Pocket Ruler", "DEFENSE", 1, "#CCFFFF"],
		["Padded Knee Braces", "DEFENSE", 1, "#CCFFFF"],
		["Heavy Corduroy Cap", "DEFENSE", 1, "#CCFFFF"],
		["Thick Felt Scarf", "DEFENSE", 1, "#CCFFFF"],
		["Leather Document Tube", "DEFENSE", 1, "#CCFFFF"],
		["Steel-Banded Hatband", "DEFENSE", 1, "#CCFFFF"],
		["Copper Watch Chain", "DEFENSE", 1, "#CCFFFF"],
		
		# Category 2: Cursed Defensive Relics (76-90, Red/Crimson "#FF0033")
		["Cursed Iron Shackles", "DEFENSE", 5, "#FF0033"],
		["Mark of the Damned", "DEFENSE", 8, "#FF0033"],
		["Voodoo Doll of the Boss", "DEFENSE", 10, "#FF0033"],
		["Demon Eyes Amulet", "DEFENSE", 4, "#FF0033"],
		["Cursed Obsidian Scarab", "DEFENSE", 6, "#FF0033"],
		["Pharaoh's Gold Mask", "DEFENSE", 200, "#FF0033"],
		["Amulet of Screaming Souls", "DEFENSE", 5, "#FF0033"],
		["Rusty Sewer Hook", "DEFENSE", 3, "#FF0033"],
		["Coffin Nail Talisman", "DEFENSE", 5, "#FF0033"],
		["Ring of Withered Flesh", "DEFENSE", 5, "#FF0033"],
		["Grave Soil Sachet", "DEFENSE", 4, "#FF0033"],
		["Vampiric Cufflinks", "DEFENSE", 3, "#FF0033"],
		["Shackles of Avarice", "DEFENSE", 500, "#FF0033"],
		["Gothic Plague Mask", "DEFENSE", 4, "#FF0033"],
		["Cursed Blood Stone", "DEFENSE", 6, "#FF0033"],
		
		# Category 3: Near-Broken/OP Defensive Gear (91-99, Gold "#FFCC00")
		["Godfather's Titanium Fedora", "DEFENSE", 10, "#FFCC00"],
		["Cheater's Kevlar Vest", "DEFENSE", 8, "#FFCC00"],
		["Absolute Aegis Shield", "DEFENSE", 15, "#FFCC00"],
		["Luckiest Penny Ever", "DEFENSE", 250, "#FFCC00"],
		["Luciano's Iron Will", "DEFENSE", 12, "#FFCC00"],
		["Bulletproof Tuxedo", "DEFENSE", 8, "#FFCC00"],
		["Saint's Golden Halo", "DEFENSE", 10, "#FFCC00"],
		["Miraculous Heart Pendant", "DEFENSE", 15, "#FFCC00"],
		["Lucifer's Crimson Cloak", "DEFENSE", 10, "#FFCC00"],
		
		# Category 4: The Screen-Wiper (100, Rainbow/Magenta "#FF00FF")
		["Doomsday Music Box", "DEFENSE", 1, "#FF00FF"]
	]


func _spawn_overworld_weapons(parent: Node2D, col: int, row: int) -> void:
	var grid_w := grid.GRID_WIDTH
	var grid_h := grid.GRID_HEIGHT
	var total_screens := grid_w * grid_h
	
	for i in range(1001):
		# Hash-based distribution with unique salt for weapons
		var screen_idx := (hash("weapon_%d" % i) % total_screens + total_screens) % total_screens
		var w_col := screen_idx % grid_w
		var w_row := screen_idx / grid_w
		
		if w_col != col or w_row != row:
			continue
			
		var is_ability := (i % 5 == 0)
		var weapon_id := ""
		if is_ability:
			var abilities := ["sonic_wave", "resonant_burst", "harmonic_shield", "echo_dash"]
			var ab_id = abilities[(i / 5) % abilities.size()]
			weapon_id = "proc_ability_" + ab_id
		else:
			weapon_id = "proc_weapon_%d" % i
			
		var unique_pickup_id := "weapon_proc_%d" % i
		
		if unique_pickup_id in GameManager.collected_overworld_items:
			continue
			
		# Hash-based position within the screen for even spread
		var pos_rng := RandomNumberGenerator.new()
		pos_rng.seed = hash("weapon_pos_%d" % i)
		var local_x := pos_rng.randf_range(160.0, 2400.0)
		var local_y := pos_rng.randf_range(80.0, 400.0)
		
		# Avoid the horizontal road band
		if local_y >= 200.0 and local_y <= 280.0:
			local_y += 100.0
			
		# Avoid vertical road intersections
		for rx in [640.0, 1280.0, 1920.0]:
			if local_x >= rx - 40.0 and local_x <= rx + 40.0:
				local_x += 80.0
				
		local_x = clampf(local_x, 80.0, 2480.0)
		local_y = clampf(local_y, 80.0, 400.0)
		
		var OverworldWeaponScript = load("res://scripts/overworld/overworld_weapon.gd")
		var weapon = Area2D.new()
		weapon.set_script(OverworldWeaponScript)
		weapon.name = "OverworldWeapon_" + unique_pickup_id
		weapon.weapon_id = weapon_id
		weapon.position = Vector2(local_x, local_y)
		weapon.collected.connect(func(w_id):
			if unique_pickup_id not in GameManager.collected_overworld_items:
				GameManager.collected_overworld_items.append(unique_pickup_id)
				SaveManager.save_game()
		)
		
		parent.add_child(weapon)


func trigger_proc_screen_kill() -> void:
	var enemies = get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.name == "BanditPatrol":
			enemy.queue_free()
	AudioManager.play_sfx("shoot")


