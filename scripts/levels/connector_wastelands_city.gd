extends Node2D
## Connector Level 2: Wastelands → City
## 4 sections with Tier 2-3 enemies, hazards, and the Gatekeeper boss.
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
	_build_section_4_boss_arena()
	_spawn_player()
	_spawn_secret_area()
	_add_boss_health_bar()


func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12)
	bg.size = Vector2(SECTION_WIDTH * 4, 240)
	bg.position = Vector2.ZERO
	bg.z_index = -20
	add_child(bg)


func _build_ground() -> void:
	# Full-width ground platform
	var ground_body := StaticBody2D.new()
	ground_body.name = "Ground"
	ground_body.position = Vector2(0, FLOOR_Y)
	ground_body.collision_layer = 4

	var ground_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(SECTION_WIDTH * 4, FLOOR_HEIGHT)
	ground_shape.shape = rect
	ground_shape.position = Vector2(SECTION_WIDTH * 2, FLOOR_HEIGHT / 2)
	ground_body.add_child(ground_shape)

	var ground_visual := ColorRect.new()
	ground_visual.color = Color(0.25, 0.2, 0.2)
	ground_visual.size = Vector2(SECTION_WIDTH * 4, FLOOR_HEIGHT)
	ground_body.add_child(ground_visual)

	add_child(ground_body)


func _build_section_1() -> void:
	# Section 1: Combat gauntlet — 4 Tier 2 enemies
	_spawn_enemy(Vector2(100, FLOOR_Y - 12), 2)
	_spawn_enemy(Vector2(180, FLOOR_Y - 12), 2)
	_spawn_enemy(Vector2(240, FLOOR_Y - 12), 2)
	_spawn_enemy(Vector2(300, FLOOR_Y - 12), 2)


func _build_section_2() -> void:
	# Section 2: Hazards (spikes + crusher) + 2 enemies
	var offset := SECTION_WIDTH

	# Spike hazard
	var spikes := Area2D.new()
	spikes.set_script(load("res://scripts/hazards/stage_hazard.gd"))
	spikes.name = "Spikes1"
	spikes.position = Vector2(offset + 100, FLOOR_Y - 4)
	spikes.hazard_type = StageHazard.HazardType.SPIKES
	spikes.damage = 3

	var spike_col := CollisionShape2D.new()
	var spike_shape := RectangleShape2D.new()
	spike_shape.size = Vector2(40, 8)
	spike_col.shape = spike_shape
	spikes.add_child(spike_col)

	# Spike visual
	var spike_visual := ColorRect.new()
	spike_visual.color = Color(0.8, 0.2, 0.2)
	spike_visual.size = Vector2(40, 8)
	spike_visual.position = Vector2(-20, -4)
	spikes.add_child(spike_visual)
	add_child(spikes)

	# Crusher hazard
	var crusher := Area2D.new()
	crusher.set_script(load("res://scripts/hazards/stage_hazard.gd"))
	crusher.name = "Crusher1"
	crusher.position = Vector2(offset + 200, FLOOR_Y - 80)
	crusher.hazard_type = StageHazard.HazardType.CRUSHER
	crusher.damage = 5
	crusher.crush_distance = 60.0

	var crush_col := CollisionShape2D.new()
	var crush_shape := RectangleShape2D.new()
	crush_shape.size = Vector2(30, 20)
	crush_col.shape = crush_shape
	crusher.add_child(crush_col)

	var crush_visual := ColorRect.new()
	crush_visual.color = Color(0.5, 0.5, 0.6)
	crush_visual.size = Vector2(30, 20)
	crush_visual.position = Vector2(-15, -10)
	crusher.add_child(crush_visual)
	add_child(crusher)

	# Enemies
	_spawn_enemy(Vector2(offset + 60, FLOOR_Y - 12), 2)
	_spawn_enemy(Vector2(offset + 280, FLOOR_Y - 12), 2)

	# Platforms to navigate hazards
	_create_platform(Vector2(offset + 80, FLOOR_Y - 50), Vector2(40, 12))
	_create_platform(Vector2(offset + 180, FLOOR_Y - 40), Vector2(40, 12))


func _build_section_3() -> void:
	# Section 3: Pre-boss area — safe zone with red orbs
	var offset := SECTION_WIDTH * 2

	# Red orb cache
	for i in range(3):
		var orb := Area2D.new()
		orb.set_script(load("res://scripts/overworld/red_orb_pickup.gd"))
		orb.position = Vector2(offset + 100 + i * 30, FLOOR_Y - 12)
		orb.amount = 10

		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 6.0
		col.shape = shape
		orb.add_child(col)

		var visual := ColorRect.new()
		visual.color = Color(0.9, 0.1, 0.1)
		visual.size = Vector2(8, 8)
		visual.position = Vector2(-4, -4)
		orb.add_child(visual)
		add_child(orb)

	# "Safe zone" label
	var label := Label.new()
	label.text = "Prepare yourself..."
	label.add_theme_font_size_override("font_size", 8)
	label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	label.position = Vector2(offset + 80, FLOOR_Y - 60)
	add_child(label)


func _build_section_4_boss_arena() -> void:
	# Section 4: Boss arena — flat, wide, with Gatekeeper boss
	var offset := SECTION_WIDTH * 3

	# Boss arena visual boundary
	var arena_bg := ColorRect.new()
	arena_bg.color = Color(0.1, 0.05, 0.05)
	arena_bg.size = Vector2(SECTION_WIDTH, 240)
	arena_bg.position = Vector2(offset, 0)
	arena_bg.z_index = -15
	add_child(arena_bg)

	# Spawn the Gatekeeper boss
	var boss := GatekeeperBoss.new()
	boss.name = "GatekeeperBoss"
	boss.position = Vector2(offset + 240, FLOOR_Y - 16)
	add_child(boss)


func _spawn_player() -> void:
	var player_scene_path := "res://scenes/player_side_scroller.tscn"
	if ResourceLoader.exists(player_scene_path):
		var scene: PackedScene = load(player_scene_path)
		var player := scene.instantiate()
		player.position = Vector2(30, FLOOR_Y - 20)
		add_child(player)
	else:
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
	enemy.health = 3 + tier * 2
	enemy.damage = tier + 1
	enemy.move_speed = 35.0 + tier * 12.0
	add_child(enemy)


func _create_platform(pos: Vector2, size: Vector2) -> void:
	var platform := StaticBody2D.new()
	platform.position = pos
	platform.collision_layer = 4

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	collision.shape = shape
	collision.position = Vector2(size.x / 2, size.y / 2)
	platform.add_child(collision)

	var visual := ColorRect.new()
	visual.color = Color(0.35, 0.35, 0.4)
	visual.size = size
	platform.add_child(visual)

	add_child(platform)


func _spawn_secret_area() -> void:
	# Hidden path above section 2
	var secret := Area2D.new()
	secret.set_script(load("res://scripts/level/secret_area.gd"))
	secret.name = "SecretArea1"
	secret.position = Vector2(SECTION_WIDTH + 200, FLOOR_Y - 120)
	secret.secret_id = "connector2_secret1"
	secret.reward_type = "red_orbs"
	secret.reward_amount = 40
	secret.discovery_trigger = SecretArea.DiscoveryTrigger.HIDDEN_PLATFORM

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(30, 20)
	collision.shape = shape
	secret.add_child(collision)
	add_child(secret)

	# Hidden platform leading to secret
	_create_platform(Vector2(SECTION_WIDTH + 140, FLOOR_Y - 110), Vector2(30, 8))


func _add_boss_health_bar() -> void:
	var bar_script_path := "res://scripts/ui/boss_health_bar.gd"
	if ResourceLoader.exists(bar_script_path):
		var bar := CanvasLayer.new()
		bar.set_script(load(bar_script_path))
		add_child(bar)


func register_enemy_defeated() -> void:
	pass
