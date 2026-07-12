extends Node2D
## Final Boss Arena — The Last Maestros encounter.
## Dark arena with the player on the left and the boss on the right.

const FLOOR_Y := 200.0
const ARENA_WIDTH := 400.0


func _ready() -> void:
	add_to_group("level")
	_build_arena()
	_spawn_player()
	_spawn_boss()
	_add_boss_health_bar()
	_add_kill_befriend_ui()


func _build_arena() -> void:
	# Dark background with subtle gradient
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.02, 0.08)
	bg.size = Vector2(ARENA_WIDTH, 240)
	bg.position = Vector2.ZERO
	bg.z_index = -20
	add_child(bg)

	# Subtle purple accent at top
	var accent := ColorRect.new()
	accent.color = Color(0.1, 0.03, 0.15, 0.5)
	accent.size = Vector2(ARENA_WIDTH, 60)
	accent.position = Vector2.ZERO
	accent.z_index = -19
	add_child(accent)

	# Ground platform
	var ground := StaticBody2D.new()
	ground.name = "Ground"
	ground.position = Vector2(0, FLOOR_Y)
	ground.collision_layer = 4

	var ground_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(ARENA_WIDTH, 40)
	ground_shape.shape = rect
	ground_shape.position = Vector2(ARENA_WIDTH / 2, 20)
	ground.add_child(ground_shape)

	var ground_visual := ColorRect.new()
	ground_visual.color = Color(0.15, 0.1, 0.18)
	ground_visual.size = Vector2(ARENA_WIDTH, 40)
	ground.add_child(ground_visual)

	add_child(ground)

	# Arena walls (prevent falling off)
	_create_wall(Vector2(-5, 0), Vector2(5, 240))
	_create_wall(Vector2(ARENA_WIDTH, 0), Vector2(5, 240))


func _create_wall(pos: Vector2, size: Vector2) -> void:
	var wall := StaticBody2D.new()
	wall.position = pos
	wall.collision_layer = 4

	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = size
	col.shape = shape
	col.position = Vector2(size.x / 2, size.y / 2)
	wall.add_child(col)

	add_child(wall)


func _spawn_player() -> void:
	var player_scene_path := "res://scenes/player_side_scroller.tscn"
	if ResourceLoader.exists(player_scene_path):
		var scene: PackedScene = load(player_scene_path)
		var player := scene.instantiate()
		player.position = Vector2(60, FLOOR_Y - 20)
		add_child(player)
	else:
		var player := PlayerSideScroller.new()
		player.position = Vector2(60, FLOOR_Y - 20)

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


func _spawn_boss() -> void:
	var boss := LastMaestros.new()
	boss.name = "LastMaestros"
	boss.position = Vector2(ARENA_WIDTH - 80, FLOOR_Y - 20)
	add_child(boss)


func _add_boss_health_bar() -> void:
	var bar_script_path := "res://scripts/ui/boss_health_bar.gd"
	if ResourceLoader.exists(bar_script_path):
		var bar := CanvasLayer.new()
		bar.set_script(load(bar_script_path))
		add_child(bar)


func _add_kill_befriend_ui() -> void:
	var ui := CanvasLayer.new()
	ui.set_script(load("res://scripts/ui/kill_befriend_ui.gd"))
	ui.name = "KillBefriendUI"
	ui.add_to_group("kill_befriend_ui")
	add_child(ui)


func register_enemy_defeated() -> void:
	pass
