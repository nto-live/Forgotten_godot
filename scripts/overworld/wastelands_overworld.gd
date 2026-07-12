extends Node2D
## Wastelands Overworld — mid-game region with barren/rusted theme.
## Builds the 4x3 grid overworld programmatically with placeholder art.

const SCREEN_W := 320
const SCREEN_H := 240
const GRID_W := 4
const GRID_H := 3

var _player: PlayerOverworld


func _ready() -> void:
	_build_ground()
	_spawn_player()
	_spawn_poi_markers()
	_spawn_enemies()
	_spawn_warp_point()
	_spawn_connector_exit()
	_spawn_story_choice_npc()
	_scatter_red_orbs()


func _build_ground() -> void:
	# Brown/grey barren ground
	var ground := ColorRect.new()
	ground.color = Color(0.35, 0.25, 0.15)
	ground.size = Vector2(SCREEN_W * GRID_W, SCREEN_H * GRID_H)
	ground.position = Vector2.ZERO
	ground.z_index = -10
	add_child(ground)

	# Cracked earth patches
	for i in range(10):
		var patch := ColorRect.new()
		patch.color = Color(0.28, 0.2, 0.12)
		patch.size = Vector2(randf_range(30, 80), randf_range(20, 50))
		patch.position = Vector2(randf_range(0, SCREEN_W * GRID_W - 80), randf_range(0, SCREEN_H * GRID_H - 50))
		patch.z_index = -9
		add_child(patch)

	# Rusted vehicle obstacles
	for i in range(5):
		var vehicle := ColorRect.new()
		vehicle.color = Color(0.4, 0.25, 0.1)
		vehicle.size = Vector2(24, 12)
		vehicle.position = Vector2(randf_range(50, SCREEN_W * GRID_W - 50), randf_range(50, SCREEN_H * GRID_H - 50))
		vehicle.z_index = -5
		add_child(vehicle)


func _spawn_player() -> void:
	var player_scene_path := "res://scenes/player_overworld.tscn"
	if ResourceLoader.exists(player_scene_path):
		var scene: PackedScene = load(player_scene_path)
		_player = scene.instantiate() as PlayerOverworld
	else:
		_player = PlayerOverworld.new()
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		_player.add_child(sprite)
		var anim := AnimationPlayer.new()
		anim.name = "AnimationPlayer"
		_player.add_child(anim)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 16)
		collision.shape = shape
		_player.add_child(collision)

	# Spawn at screen (0,1) — entrance from connector
	_player.position = Vector2(SCREEN_W * 0 + 40, SCREEN_H * 1 + SCREEN_H / 2)
	add_child(_player)


func _spawn_poi_markers() -> void:
	# Scrap Town at (1,1)
	var poi1 := Area2D.new()
	poi1.set_script(load("res://scripts/overworld/poi_marker.gd"))
	poi1.position = Vector2(SCREEN_W * 1 + SCREEN_W / 2, SCREEN_H * 1 + SCREEN_H / 2)
	poi1.location_name = "Scrap Town"
	poi1.poi_type = "town"
	poi1.region = "wastelands"

	var col1 := CollisionShape2D.new()
	var shape1 := RectangleShape2D.new()
	shape1.size = Vector2(20, 20)
	col1.shape = shape1
	poi1.add_child(col1)
	add_child(poi1)

	# Rusted Tower at (2,0)
	var poi2 := Area2D.new()
	poi2.set_script(load("res://scripts/overworld/poi_marker.gd"))
	poi2.position = Vector2(SCREEN_W * 2 + SCREEN_W / 2, SCREEN_H * 0 + SCREEN_H / 2)
	poi2.location_name = "Rusted Tower"
	poi2.poi_type = "landmark"
	poi2.region = "wastelands"

	var col2 := CollisionShape2D.new()
	var shape2 := RectangleShape2D.new()
	shape2.size = Vector2(20, 20)
	col2.shape = shape2
	poi2.add_child(col2)
	add_child(poi2)


func _spawn_enemies() -> void:
	# Tier 2 enemies scattered across the wastelands
	var enemy_positions := [
		Vector2(SCREEN_W * 1 + 80, SCREEN_H * 1 + 180),
		Vector2(SCREEN_W * 2 + 150, SCREEN_H * 1 + 100),
		Vector2(SCREEN_W * 2 + 250, SCREEN_H * 2 + 120),
		Vector2(SCREEN_W * 3 + 100, SCREEN_H * 0 + 180),
	]

	for pos in enemy_positions:
		var enemy := _create_overworld_enemy(pos)
		add_child(enemy)


func _create_overworld_enemy(pos: Vector2) -> Node2D:
	# Simple overworld enemy indicator (not full EnemyBase — that's for side-scrolling)
	var enemy := Area2D.new()
	enemy.position = pos

	var sprite := ColorRect.new()
	sprite.color = Color(0.9, 0.5, 0.1)  # Orange for Tier 2
	sprite.size = Vector2(12, 12)
	sprite.position = Vector2(-6, -6)
	enemy.add_child(sprite)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 12)
	collision.shape = shape
	enemy.add_child(collision)

	return enemy


func _spawn_warp_point() -> void:
	var warp := Area2D.new()
	warp.set_script(load("res://scripts/overworld/warp_point.gd"))
	warp.name = "WarpPoint"
	warp.position = Vector2(SCREEN_W * 0 + 40, SCREEN_H * 1 + SCREEN_H / 2 + 30)
	warp.location_id = "wastelands_entrance"
	warp.display_name = "Wastelands Entrance"
	warp.region = "wastelands"

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16, 16)
	collision.shape = shape
	warp.add_child(collision)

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
	exit.from_region = "wastelands"
	exit.to_region = "city_center"

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 60)
	collision.shape = shape
	exit.add_child(collision)

	var arrow := Label.new()
	arrow.text = "→ EXIT"
	arrow.add_theme_font_size_override("font_size", 8)
	arrow.add_theme_color_override("font_color", Color(1.0, 1.0, 0.3))
	arrow.position = Vector2(-20, -30)
	exit.add_child(arrow)

	add_child(exit)


func _spawn_story_choice_npc() -> void:
	# Mid-game story choice: Mobster/Musician decision
	var npc := Area2D.new()
	npc.name = "StoryChoiceNPC_Wastelands"
	npc.position = Vector2(SCREEN_W * 1 + 200, SCREEN_H * 2 + 100)

	var sprite := ColorRect.new()
	sprite.color = Color(0.4, 0.4, 0.5)
	sprite.size = Vector2(10, 18)
	sprite.position = Vector2(-5, -18)
	npc.add_child(sprite)

	var label := Label.new()
	label.text = "Stranger"
	label.add_theme_font_size_override("font_size", 6)
	label.position = Vector2(-15, -28)
	npc.add_child(label)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 24)
	collision.shape = shape
	collision.position = Vector2(0, -9)
	npc.add_child(collision)

	npc.body_entered.connect(_on_wastelands_story_npc_entered)
	add_child(npc)


func _on_wastelands_story_npc_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if StoryManager.has_flag("wastelands_choice_made"):
		return

	var choices := [
		{
			"text": "Accept the heist job",
			"affinity_shift": -15,
			"flags": ["chose_heist", "wastelands_choice_made"]
		},
		{
			"text": "Refuse and perform music",
			"affinity_shift": 15,
			"flags": ["chose_music", "wastelands_choice_made"]
		}
	]

	var choice_ui = get_tree().get_first_node_in_group("story_choice_ui")
	if choice_ui == null:
		var ui_script := load("res://scripts/ui/story_choice_ui.gd")
		if ui_script:
			choice_ui = CanvasLayer.new()
			choice_ui.set_script(ui_script)
			choice_ui.add_to_group("story_choice_ui")
			get_tree().root.add_child(choice_ui)
			await get_tree().process_frame

	if choice_ui and choice_ui.has_method("show_choices"):
		choice_ui.show_choices(choices)


func _scatter_red_orbs() -> void:
	var orb_positions := [
		Vector2(SCREEN_W * 0 + 200, SCREEN_H * 0 + 150),
		Vector2(SCREEN_W * 1 + 100, SCREEN_H * 2 + 60),
		Vector2(SCREEN_W * 3 + 200, SCREEN_H * 1 + 180),
		Vector2(SCREEN_W * 2 + 50, SCREEN_H * 0 + 100),
	]

	for pos in orb_positions:
		var orb := Area2D.new()
		orb.set_script(load("res://scripts/overworld/red_orb_pickup.gd"))
		orb.position = pos
		orb.amount = 8

		var collision := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 6.0
		collision.shape = shape
		orb.add_child(collision)

		var sprite := ColorRect.new()
		sprite.color = Color(0.9, 0.1, 0.1)
		sprite.size = Vector2(8, 8)
		sprite.position = Vector2(-4, -4)
		orb.add_child(sprite)

		add_child(orb)
