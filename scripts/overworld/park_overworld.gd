extends Node2D
## Park Overworld — the starting area of the critical path.
## Builds the 4x3 grid overworld programmatically with placeholder art.

const SCREEN_W := 320
const SCREEN_H := 240
const GRID_W := 4
const GRID_H := 3

var _player: PlayerOverworld
var _story_choice_ui: Node


func _ready() -> void:
	_build_ground()
	_spawn_player()
	_spawn_woman_npc()
	_spawn_hint_npc()
	_spawn_dog_companion()
	_spawn_warp_point()
	_spawn_connector_exit()
	_spawn_story_choice_npc()
	_scatter_red_orbs()
	_add_park_systems()
	_spawn_serene_house_secret()


func _build_ground() -> void:
	# Green park ground covering the full grid
	var ground := ColorRect.new()
	ground.color = Color(0.15, 0.45, 0.15)
	ground.size = Vector2(SCREEN_W * GRID_W, SCREEN_H * GRID_H)
	ground.position = Vector2.ZERO
	ground.z_index = -10
	add_child(ground)

	# Decorative darker patches for variety
	for i in range(8):
		var patch := ColorRect.new()
		patch.color = Color(0.12, 0.38, 0.12)
		patch.size = Vector2(randf_range(40, 100), randf_range(30, 60))
		patch.position = Vector2(randf_range(0, SCREEN_W * GRID_W - 100), randf_range(0, SCREEN_H * GRID_H - 60))
		patch.z_index = -9
		add_child(patch)

	# Trees (dark green rectangles) scattered around edges
	for i in range(12):
		var tree := ColorRect.new()
		tree.color = Color(0.08, 0.3, 0.08)
		tree.size = Vector2(16, 20)
		tree.position = Vector2(randf_range(0, SCREEN_W * GRID_W - 16), randf_range(0, SCREEN_H * GRID_H - 20))
		tree.z_index = -5
		add_child(tree)


func _spawn_player() -> void:
	# Load existing player_overworld scene if available, otherwise create minimal one.
	var player_scene_path := "res://scenes/player_overworld.tscn"
	if ResourceLoader.exists(player_scene_path):
		var scene: PackedScene = load(player_scene_path)
		_player = scene.instantiate() as PlayerOverworld
	else:
		_player = _create_minimal_player()

	# Spawn at screen (1,1) center
	_player.position = Vector2(SCREEN_W * 1 + SCREEN_W / 2, SCREEN_H * 1 + SCREEN_H / 2)
	add_child(_player)


func _create_minimal_player() -> PlayerOverworld:
	# Fallback: create a minimal PlayerOverworld programmatically.
	var player := PlayerOverworld.new()

	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	player.add_child(sprite)

	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	player.add_child(anim)

	var stats_script_path := "res://scripts/player/player_stats.gd"
	if ResourceLoader.exists(stats_script_path):
		var stats_node := Node.new()
		stats_node.name = "PlayerStats"
		stats_node.set_script(load(stats_script_path))
		player.add_child(stats_node)

	# Collision shape
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 16)
	collision.shape = shape
	player.add_child(collision)

	return player


func _spawn_woman_npc() -> void:
	# Woman NPC at screen (1,1)
	var npc := Area2D.new()
	npc.name = "WomanNPC"
	npc.position = Vector2(SCREEN_W * 1 + 100, SCREEN_H * 1 + 140)

	var sprite := ColorRect.new()
	sprite.color = Color(0.9, 0.6, 0.7)
	sprite.size = Vector2(10, 18)
	sprite.position = Vector2(-5, -18)
	npc.add_child(sprite)

	var label := Label.new()
	label.text = "Woman"
	label.add_theme_font_size_override("font_size", 7)
	label.position = Vector2(-15, -28)
	npc.add_child(label)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 18)
	collision.shape = shape
	collision.position = Vector2(0, -9)
	npc.add_child(collision)

	add_child(npc)


func _spawn_hint_npc() -> void:
	# Hint NPC near player spawn
	var npc := Area2D.new()
	npc.name = "HintNPC"
	npc.position = Vector2(SCREEN_W * 1 + 200, SCREEN_H * 1 + 100)

	var sprite := ColorRect.new()
	sprite.color = Color(0.6, 0.8, 0.6)
	sprite.size = Vector2(10, 16)
	sprite.position = Vector2(-5, -16)
	npc.add_child(sprite)

	var label := Label.new()
	label.text = "Head east to\nfind the way out"
	label.add_theme_font_size_override("font_size", 6)
	label.position = Vector2(-30, -40)
	npc.add_child(label)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(10, 16)
	collision.shape = shape
	collision.position = Vector2(0, -8)
	npc.add_child(collision)

	add_child(npc)


func _spawn_dog_companion() -> void:
	# Dog companion wandering the park
	var dog_scene_path := "res://scenes/dog_companion.tscn"
	var dog: Node2D

	if ResourceLoader.exists(dog_scene_path):
		dog = load(dog_scene_path).instantiate()
	else:
		dog = DogCompanion.new()
		dog.name = "DogCompanion"
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		dog.add_child(sprite)
		var anim := AnimationPlayer.new()
		anim.name = "AnimationPlayer"
		dog.add_child(anim)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(14, 10)
		collision.shape = shape
		collision.position = Vector2(0, -5)
		dog.add_child(collision)

	dog.position = Vector2(SCREEN_W * 1 + 60, SCREEN_H * 2 + 80)
	add_child(dog)


func _spawn_warp_point() -> void:
	# WarpPoint at screen (1,1)
	var warp_scene_path := "res://scenes/overworld/warp_point.tscn"
	var warp: Area2D

	if ResourceLoader.exists(warp_scene_path):
		warp = load(warp_scene_path).instantiate()
	else:
		warp = Area2D.new()
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(16, 16)
		collision.shape = shape
		warp.add_child(collision)

	warp.name = "WarpPoint"
	warp.position = Vector2(SCREEN_W * 1 + SCREEN_W / 2, SCREEN_H * 1 + SCREEN_H / 2 + 30)
	if "location_id" in warp:
		warp.location_id = "park_center"
	if "display_name" in warp:
		warp.display_name = "Park Center"
	if "region" in warp:
		warp.region = "park"

	# Visual indicator
	var indicator := ColorRect.new()
	indicator.name = "Indicator"
	indicator.color = Color(0.3, 0.8, 1.0, 0.6)
	indicator.size = Vector2(12, 12)
	indicator.position = Vector2(-6, -6)
	warp.add_child(indicator)

	add_child(warp)


func _spawn_connector_exit() -> void:
	# ConnectorExit at right edge of screen (3,1)
	var exit := Area2D.new()
	exit.name = "ConnectorExit"
	exit.set_script(load("res://scripts/overworld/connector_exit.gd"))
	exit.position = Vector2(SCREEN_W * 4 - 10, SCREEN_H * 1 + SCREEN_H / 2)
	exit.from_region = "park"
	exit.to_region = "wastelands"

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 60)
	collision.shape = shape
	exit.add_child(collision)

	# Visual indicator — arrow pointing right
	var arrow := Label.new()
	arrow.text = "→ EXIT"
	arrow.add_theme_font_size_override("font_size", 8)
	arrow.add_theme_color_override("font_color", Color(1.0, 1.0, 0.3))
	arrow.position = Vector2(-20, -30)
	exit.add_child(arrow)

	add_child(exit)


func _spawn_story_choice_npc() -> void:
	# Story choice NPC — Woman asks for help (Park choice)
	var npc := Area2D.new()
	npc.name = "StoryChoiceNPC_Park"
	npc.position = Vector2(SCREEN_W * 0 + 160, SCREEN_H * 1 + 120)

	var sprite := ColorRect.new()
	sprite.color = Color(0.8, 0.5, 0.9)
	sprite.size = Vector2(10, 18)
	sprite.position = Vector2(-5, -18)
	npc.add_child(sprite)

	var label := Label.new()
	label.text = "Troubled\nWoman"
	label.add_theme_font_size_override("font_size", 6)
	label.position = Vector2(-20, -35)
	npc.add_child(label)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 24)
	collision.shape = shape
	collision.position = Vector2(0, -9)
	npc.add_child(collision)

	npc.body_entered.connect(_on_story_npc_entered)
	add_child(npc)


func _on_story_npc_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if StoryManager.has_flag("park_choice_made"):
		return

	# Show story choice
	var choices := [
		{
			"text": "Intimidate the thugs",
			"affinity_shift": -10,
			"flags": ["chose_intimidation", "park_choice_made"]
		},
		{
			"text": "Talk them down peacefully",
			"affinity_shift": 10,
			"flags": ["chose_peace", "park_choice_made"]
		}
	]

	# Find or create StoryChoiceUI
	var choice_ui = get_tree().get_first_node_in_group("story_choice_ui")
	if choice_ui == null:
		var ui_script := load("res://scripts/ui/story_choice_ui.gd")
		if ui_script:
			choice_ui = CanvasLayer.new()
			choice_ui.set_script(ui_script)
			choice_ui.add_to_group("story_choice_ui")
			get_tree().root.add_child(choice_ui)
			# Wait a frame for _ready
			await get_tree().process_frame

	if choice_ui and choice_ui.has_method("show_choices"):
		choice_ui.show_choices(choices)


func _scatter_red_orbs() -> void:
	# Place a few red orbs around the park
	var orb_positions := [
		Vector2(SCREEN_W * 0 + 80, SCREEN_H * 0 + 100),
		Vector2(SCREEN_W * 2 + 200, SCREEN_H * 2 + 150),
		Vector2(SCREEN_W * 3 + 100, SCREEN_H * 0 + 80),
	]

	for pos in orb_positions:
		var orb := Area2D.new()
		orb.set_script(load("res://scripts/overworld/red_orb_pickup.gd"))
		orb.position = pos
		orb.amount = 5

		var collision := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 6.0
		collision.shape = shape
		orb.add_child(collision)

		# Visual
		var sprite := ColorRect.new()
		sprite.color = Color(0.9, 0.1, 0.1)
		sprite.size = Vector2(8, 8)
		sprite.position = Vector2(-4, -4)
		orb.add_child(sprite)

		add_child(orb)


func _add_park_systems() -> void:
	# Add ParkStageController (handles visual restoration stages)
	var stage_ctrl := ParkStageController.new()
	stage_ctrl.name = "ParkStageController"
	add_child(stage_ctrl)

	# Add ParkPopulator (spawns rescued NPCs and cats)
	var populator := ParkPopulator.new()
	populator.name = "ParkPopulator"
	populator.park_bounds = Rect2(0, 0, SCREEN_W * GRID_W, SCREEN_H * GRID_H)
	add_child(populator)


func _spawn_serene_house_secret() -> void:
	# The Serene House is hidden BEYOND the top barrier of the park overworld.
	# A hedge wall runs along the top edge (y=0) of the grid. A small gap in the
	# hedge (at screen 2, center-left) lets observant players slip through to find
	# the house in the hidden area above the barrier (negative y coordinates).

	# --- Top-edge hedge barrier ---
	# Hedge segments span the full width EXCEPT for a narrow 24px gap.
	var hedge_y := 6.0  # Barrier runs along top edge
	var gap_x_start := SCREEN_W * 2 + 60  # Gap in screen (2,0) area
	var gap_width := 24.0

	# Left hedge segment: from x=0 to just before the gap
	var left_hedge := StaticBody2D.new()
	left_hedge.name = "TopHedge_Left"
	left_hedge.position = Vector2(gap_x_start / 2.0, hedge_y)
	var left_col := CollisionShape2D.new()
	var left_shape := RectangleShape2D.new()
	left_shape.size = Vector2(gap_x_start, 12)
	left_col.shape = left_shape
	left_hedge.add_child(left_col)
	add_child(left_hedge)

	# Left hedge visual (dark green strip)
	var left_visual := ColorRect.new()
	left_visual.color = Color(0.05, 0.28, 0.05)
	left_visual.size = Vector2(gap_x_start, 12)
	left_visual.position = Vector2(0, 0)
	left_visual.z_index = -2
	add_child(left_visual)

	# Right hedge segment: from after the gap to the right edge of the grid
	var right_x_start := gap_x_start + gap_width
	var right_width := SCREEN_W * GRID_W - right_x_start
	var right_hedge := StaticBody2D.new()
	right_hedge.name = "TopHedge_Right"
	right_hedge.position = Vector2(right_x_start + right_width / 2.0, hedge_y)
	var right_col := CollisionShape2D.new()
	var right_shape := RectangleShape2D.new()
	right_shape.size = Vector2(right_width, 12)
	right_col.shape = right_shape
	right_hedge.add_child(right_col)
	add_child(right_hedge)

	# Right hedge visual
	var right_visual := ColorRect.new()
	right_visual.color = Color(0.05, 0.28, 0.05)
	right_visual.size = Vector2(right_width, 12)
	right_visual.position = Vector2(right_x_start, 0)
	right_visual.z_index = -2
	add_child(right_visual)

	# --- SecretLocation placed BEYOND the barrier (negative y, hidden area) ---
	var secret := Area2D.new()
	secret.name = "SecretLocation_SereneHouse"
	secret.set_script(load("res://scripts/overworld/secret_location.gd"))
	# Positioned above the barrier, through the gap, in the hidden region
	secret.position = Vector2(gap_x_start + gap_width / 2.0, -40)
	secret.location_id = "serene_house"
	secret.discovery_type = "walk"
	secret.display_name = "Serene House"

	var interior_scene_path := "res://scenes/secrets/serene_house.tscn"
	if ResourceLoader.exists(interior_scene_path):
		secret.interior_scene = load(interior_scene_path)

	# Collision shape for the trigger area
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 28)
	collision.shape = shape
	secret.add_child(collision)

	# Blue angled house marker sprite — uses a Polygon2D for a house silhouette
	# (pentagon shape: rectangle body + triangular roof) that is distinct from all
	# other overworld sprites which use simple rectangles.
	var house_marker := Node2D.new()
	house_marker.name = "HouseMarker"
	house_marker.rotation_degrees = 10.0  # Angled between 5-15 degrees

	# House body (rectangle portion)
	var body := Polygon2D.new()
	body.name = "HouseBody"
	body.polygon = PackedVector2Array([
		Vector2(-8, -4),   # top-left of body
		Vector2(8, -4),    # top-right of body
		Vector2(8, 12),    # bottom-right
		Vector2(-8, 12),   # bottom-left
	])
	body.color = Color(0.2, 0.4, 0.85)  # Blue — unique among overworld colors
	house_marker.add_child(body)

	# House roof (triangle)
	var roof := Polygon2D.new()
	roof.name = "HouseRoof"
	roof.polygon = PackedVector2Array([
		Vector2(-10, -4),  # left eave
		Vector2(10, -4),   # right eave
		Vector2(0, -14),   # peak
	])
	roof.color = Color(0.15, 0.3, 0.7)  # Slightly darker blue for roof
	house_marker.add_child(roof)

	secret.add_child(house_marker)
	add_child(secret)
