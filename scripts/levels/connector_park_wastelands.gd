extends Node2D
## Connector Level 1: Park → Wastelands
## 3 sections of side-scrolling gameplay with Tier 1-2 enemies.
## Built programmatically with placeholder art.

const SECTION_WIDTH := 320.0
const FLOOR_Y := 200.0
const FLOOR_HEIGHT := 40.0


func _ready() -> void:
	add_to_group("level")
	_build_background()
	_build_ground()
	_build_section_1()
	_build_section_2()
	_build_section_3()
	_spawn_player()
	_spawn_secret_area()
	_spawn_level_end_trigger()
	_add_boss_health_bar()


func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.12, 0.18, 0.25)
	bg.size = Vector2(SECTION_WIDTH * 3, 240)
	bg.position = Vector2.ZERO
	bg.z_index = -20
	add_child(bg)


func _build_ground() -> void:
	# Full-width ground platform
	var ground_body := StaticBody2D.new()
	ground_body.name = "Ground"
	ground_body.position = Vector2(0, FLOOR_Y)

	var ground_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(SECTION_WIDTH * 3, FLOOR_HEIGHT)
	ground_shape.shape = rect
	ground_shape.position = Vector2(SECTION_WIDTH * 1.5, FLOOR_HEIGHT / 2)
	ground_body.add_child(ground_shape)
	ground_body.collision_layer = 4  # Ground layer

	# Visual
	var ground_visual := ColorRect.new()
	ground_visual.color = Color(0.3, 0.3, 0.3)
	ground_visual.size = Vector2(SECTION_WIDTH * 3, FLOOR_HEIGHT)
	ground_visual.position = Vector2(0, 0)
	ground_body.add_child(ground_visual)

	add_child(ground_body)


func _build_section_1() -> void:
	# Section 1: flat ground, 2 Tier 1 enemies
	_spawn_enemy(Vector2(180, FLOOR_Y - 12), 1)
	_spawn_enemy(Vector2(260, FLOOR_Y - 12), 1)


func _build_section_2() -> void:
	# Section 2: platforms + 3 enemies + pit hazard
	var offset := SECTION_WIDTH

	# Floating platform 1
	_create_platform(Vector2(offset + 60, FLOOR_Y - 60), Vector2(60, 12))
	# Floating platform 2
	_create_platform(Vector2(offset + 160, FLOOR_Y - 90), Vector2(50, 12))
	# Floating platform 3
	_create_platform(Vector2(offset + 250, FLOOR_Y - 50), Vector2(50, 12))

	# Enemies on platforms and ground
	_spawn_enemy(Vector2(offset + 80, FLOOR_Y - 72), 1)
	_spawn_enemy(Vector2(offset + 180, FLOOR_Y - 102), 2)
	_spawn_enemy(Vector2(offset + 270, FLOOR_Y - 62), 1)


func _build_section_3() -> void:
	# Section 3: exit area
	var offset := SECTION_WIDTH * 2

	# A few more platforms leading to exit
	_create_platform(Vector2(offset + 50, FLOOR_Y - 40), Vector2(40, 12))
	_spawn_enemy(Vector2(offset + 100, FLOOR_Y - 12), 2)


func _spawn_player() -> void:
	var player_scene_path := "res://scenes/player_side_scroller.tscn"
	if ResourceLoader.exists(player_scene_path):
		var scene: PackedScene = load(player_scene_path)
		var player := scene.instantiate()
		player.position = Vector2(30, FLOOR_Y - 20)
		add_child(player)
	else:
		# Minimal fallback
		var player := PlayerSideScroller.new()
		player.position = Vector2(30, FLOOR_Y - 20)

		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		player.add_child(sprite)

		var anim := AnimationPlayer.new()
		anim.name = "AnimationPlayer"
		player.add_child(anim)

		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 24)
		collision.shape = shape
		collision.position = Vector2(0, -12)
		player.add_child(collision)

		var stats_path := "res://scripts/player/player_stats.gd"
		if ResourceLoader.exists(stats_path):
			var stats_node := Node.new()
			stats_node.name = "PlayerStats"
			stats_node.set_script(load(stats_path))
			player.add_child(stats_node)

		add_child(player)


func _spawn_enemy(pos: Vector2, tier: int) -> void:
	var enemy_scene_path := "res://scenes/enemies/enemy_base.tscn"
	var enemy: EnemyBase

	if ResourceLoader.exists(enemy_scene_path):
		enemy = load(enemy_scene_path).instantiate() as EnemyBase
	else:
		enemy = EnemyBase.new()
		var sprite := Sprite2D.new()
		sprite.name = "Sprite2D"
		enemy.add_child(sprite)
		var anim := AnimationPlayer.new()
		anim.name = "AnimationPlayer"
		enemy.add_child(anim)
		var collision := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 24)
		collision.shape = shape
		collision.position = Vector2(0, -12)
		enemy.add_child(collision)

	enemy.position = pos
	enemy.difficulty_tier = tier
	enemy.health = 2 + tier
	enemy.damage = tier
	enemy.move_speed = 30.0 + tier * 10.0
	add_child(enemy)


func _create_platform(pos: Vector2, size: Vector2) -> void:
	var platform := StaticBody2D.new()
	platform.position = pos
	platform.collision_layer = 4  # Ground layer

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	collision.position = Vector2(size.x / 2, size.y / 2)
	platform.add_child(collision)

	var visual := ColorRect.new()
	visual.color = Color(0.4, 0.4, 0.45)
	visual.size = size
	platform.add_child(visual)

	add_child(platform)


func _spawn_secret_area() -> void:
	# Secret area in section 2 — breakable wall hiding red orbs
	var secret := Area2D.new()
	secret.set_script(load("res://scripts/level/secret_area.gd"))
	secret.name = "SecretArea1"
	secret.position = Vector2(SECTION_WIDTH + 280, FLOOR_Y - 30)
	secret.secret_id = "connector1_secret1"
	secret.reward_type = "red_orbs"
	secret.reward_amount = 25
	secret.discovery_trigger = SecretArea.DiscoveryTrigger.BREAKABLE_WALL

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 24)
	collision.shape = shape
	secret.add_child(collision)
	add_child(secret)

	# Breakable wall in front of secret
	var wall := StaticBody2D.new()
	wall.set_script(load("res://scripts/level/breakable_wall.gd"))
	wall.name = "BreakableWall1"
	wall.position = Vector2(SECTION_WIDTH + 265, FLOOR_Y - 30)
	wall.hp = 5
	wall.linked_secret_id = "connector1_secret1"
	wall.collision_layer = 4

	var wall_col := CollisionShape2D.new()
	var wall_shape := RectangleShape2D.new()
	wall_shape.size = Vector2(12, 24)
	wall_col.shape = wall_shape
	wall.add_child(wall_col)

	var wall_sprite := Sprite2D.new()
	wall_sprite.name = "Sprite2D"
	var img := Image.create(12, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.5, 0.4, 0.3))
	wall_sprite.texture = ImageTexture.create_from_image(img)
	wall.add_child(wall_sprite)

	add_child(wall)


func _spawn_level_end_trigger() -> void:
	# Level end trigger at the far right
	var trigger := Area2D.new()
	trigger.set_script(load("res://scripts/level/level_end_trigger.gd"))
	trigger.name = "LevelEndTrigger"
	trigger.position = Vector2(SECTION_WIDTH * 3 - 20, FLOOR_Y - 30)
	trigger.unlock_region = "wastelands"
	trigger.target_region = "wastelands"

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(20, 60)
	collision.shape = shape
	trigger.add_child(collision)

	# Visual indicator
	var flag := ColorRect.new()
	flag.color = Color(0.2, 1.0, 0.2)
	flag.size = Vector2(8, 40)
	flag.position = Vector2(-4, -50)
	trigger.add_child(flag)

	var label := Label.new()
	label.text = "EXIT"
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color.GREEN)
	label.position = Vector2(-12, -60)
	trigger.add_child(label)

	add_child(trigger)


func _add_boss_health_bar() -> void:
	# Add BossHealthBar for potential mini-boss usage
	var bar_script_path := "res://scripts/ui/boss_health_bar.gd"
	if ResourceLoader.exists(bar_script_path):
		var bar := CanvasLayer.new()
		bar.set_script(load(bar_script_path))
		add_child(bar)


func register_enemy_defeated() -> void:
	# Called by EnemyBase on death — track for level completion
	pass
