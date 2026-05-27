class_name LevelController
extends Node2D
## Level controller managing wave-based encounters (Zelda II style).

signal wave_started(wave_index: int)
signal wave_cleared(wave_index: int)
signal level_cleared

enum LevelType { STREET, CATHEDRAL, SEWER }
enum LevelDifficulty { EASY, MEDIUM, HARD, VERY_HARD }

@export var level_type: LevelType = LevelType.STREET
@export var difficulty: LevelDifficulty = LevelDifficulty.EASY
@export var level_name := "Level"

var waves: Array[Dictionary] = []
var current_wave_index := -1
var enemies_alive_in_wave := 0
var total_enemies_defeated := 0
var is_cleared := false


func _ready() -> void:
	add_to_group("level")


func initialize_waves(wave_data: Array[Dictionary]) -> void:
	waves = wave_data


func start_waves() -> void:
	if waves.is_empty():
		level_cleared.emit()
		return
		
	var player_stats := GameManager.player_stats
	if player_stats and player_stats.has_item("DoomsdayMusicBox"):
		player_stats.remove_item("DoomsdayMusicBox")
		_trigger_doomsday_wipe()
		return
		
	await get_tree().create_timer(1.0).timeout
	_advance_wave()


func _trigger_doomsday_wipe() -> void:
	var canvas_layer := CanvasLayer.new()
	canvas_layer.layer = 100
	add_child(canvas_layer)
	
	var flash := ColorRect.new()
	flash.color = Color.WHITE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas_layer.add_child(flash)
	
	AudioManager.play_sfx("levelup")
	
	var label := Label.new()
	label.text = "DOOMSDAY WIPED"
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color.RED)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas_layer.add_child(label)
	
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 1.5)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 1.5)
	tween.tween_callback(canvas_layer.queue_free)
	
	is_cleared = true
	level_cleared.emit()
	AudioManager.play_victory_then_playlist()
	GameManager.save_progress()
	
	var dog := get_tree().get_first_node_in_group("dog_companion")
	if dog and dog.has_method("on_poi_cleared"):
		dog.on_poi_cleared()
		
	var sabbatical := get_tree().get_first_node_in_group("sabbatical")
	if sabbatical and sabbatical.has_method("increment_pois_cleared"):
		sabbatical.increment_pois_cleared()


func _advance_wave() -> void:
	current_wave_index += 1
	
	if current_wave_index >= waves.size():
		_on_all_waves_cleared()
		return
	
	var wave: Dictionary = waves[current_wave_index]
	wave_started.emit(current_wave_index)
	
	var spawned := 0
	var enemy_scenes: Array = wave.get("enemy_scenes", [])
	var spawn_positions: Array = wave.get("spawn_positions", [])
	
	var count := mini(enemy_scenes.size(), spawn_positions.size())
	for i in count:
		if enemy_scenes[i] == null:
			continue
		
		var enemy: Node2D = null
		if enemy_scenes[i] is String:
			if enemy_scenes[i] == "Boss":
				# Boss wave — create boss and show health bar
				var generator := get_parent() as LevelGenerator
				var boss_name: String = wave.get("boss_name", "BOSS")
				if generator and generator.has_method("create_boss_instance"):
					enemy = generator.create_boss_instance(boss_name)
				if enemy:
					# Connect boss to health bar
					var boss_bar := get_tree().get_first_node_in_group("boss_health_bar")
					if not boss_bar:
						for node in get_parent().get_children():
							if node is BossHealthBar:
								boss_bar = node
								break
					if boss_bar and boss_bar is BossHealthBar:
						var boss_enemy := enemy as BossEnemy
						if boss_enemy:
							boss_bar.show_boss(boss_name, boss_enemy.health, boss_enemy.total_phases)
							# Update health bar whenever boss takes damage
							boss_enemy.set_meta("boss_bar", boss_bar)
							boss_enemy.defeated.connect(func(_xp, _cash):
								boss_bar.hide_boss()
							)
					# Switch to boss music
					AudioManager.play_music("d_CR6091")
			else:
				enemy = _create_enemy_by_type(enemy_scenes[i])
		elif enemy_scenes[i] is PackedScene:
			enemy = enemy_scenes[i].instantiate() as Node2D
		
		if enemy != null:
			var pos: Vector2 = spawn_positions[i] as Vector2
			enemy.global_position = pos
			add_child(enemy)
			spawned += 1
	
	enemies_alive_in_wave = spawned
	
	if spawned == 0:
		_advance_wave()


func _create_enemy_by_type(type_name: String) -> Node2D:
	# Find the LevelGenerator in the scene tree to use its factory method
	var generator := get_parent() as LevelGenerator
	if generator and generator.has_method("create_enemy_instance"):
		return generator.create_enemy_instance(type_name)
	
	# Fallback: create a basic enemy directly
	var script_map := {
		"StreetBrute": "res://scripts/enemy/street_brute.gd",
		"RiotEnforcer": "res://scripts/enemy/riot_enforcer.gd",
		"RazorHound": "res://scripts/enemy/razor_hound.gd",
		"BoneSoldier": "res://scripts/enemy/bone_soldier.gd",
		"SmokeMystic": "res://scripts/enemy/smoke_mystic.gd",
		"SewerCrawler": "res://scripts/enemy/sewer_crawler.gd",
		"FloatingWatcher": "res://scripts/enemy/floating_watcher.gd",
	}
	
	if not script_map.has(type_name):
		push_warning("LevelController: Unknown enemy type '%s'" % type_name)
		return null
	
	var enemy := CharacterBody2D.new()
	var script_res := load(script_map[type_name])
	if script_res == null:
		push_warning("LevelController: Failed to load script for '%s'" % type_name)
		enemy.queue_free()
		return null
	enemy.set_script(script_res)
	enemy.name = type_name
	enemy.collision_layer = 2
	enemy.collision_mask = 4
	
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -12)
	# Don't assign texture here — let _setup_sprite() in enemy_base.gd handle it
	enemy.add_child(sprite)
	
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	col.position = Vector2(0, -12)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12.0, 24.0)
	col.shape = shape
	enemy.add_child(col)
	
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	enemy.add_child(anim)
	
	return enemy


func register_enemy_defeated() -> void:
	enemies_alive_in_wave -= 1
	total_enemies_defeated += 1
	
	if enemies_alive_in_wave <= 0:
		_on_wave_cleared()


func _on_wave_cleared() -> void:
	var wave: Dictionary = waves[current_wave_index]
	wave_cleared.emit(current_wave_index)
	
	# Grant wave bonus
	var player_stats := GameManager.player_stats
	if player_stats:
		var xp_bonus: int = wave.get("xp_bonus", 0)
		var cash_bonus: int = wave.get("cash_bonus", 0)
		if xp_bonus > 0:
			player_stats.add_xp(xp_bonus)
		if cash_bonus > 0:
			player_stats.add_cash(cash_bonus)
	
	# Delay before next wave
	await get_tree().create_timer(1.5).timeout
	_advance_wave()


func _on_all_waves_cleared() -> void:
	if not is_cleared:
		is_cleared = true
		level_cleared.emit()
		AudioManager.play_sfx("coin")
		AudioManager.play_victory_then_playlist()
		GameManager.save_progress()
		
		# Notify dog companion
		var dog := get_tree().get_first_node_in_group("dog_companion")
		if dog and dog.has_method("on_poi_cleared"):
			dog.on_poi_cleared()
		
		# Notify sabbatical system
		var sabbatical := get_tree().get_first_node_in_group("sabbatical")
		if sabbatical and sabbatical.has_method("increment_pois_cleared"):
			sabbatical.increment_pois_cleared()


func get_current_wave() -> int:
	return current_wave_index + 1


func get_total_waves() -> int:
	return waves.size()


func trigger_proc_screen_kill() -> void:
	_trigger_doomsday_wipe()
