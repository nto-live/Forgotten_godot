class_name BanditEncounter
extends Node2D
## A single-screen bandit encounter. Quick fight — defeat all enemies to win.
## Rewards health and ammo on victory.
## Supports rescue encounters: if GameManager has "rescue_target_npc_id" metadata,
## spawns a damageable NPC that the player must protect from bandits.

signal encounter_won
signal encounter_lost
signal rescue_success
signal rescue_failed

var threat_level: int = 1
var enemies_alive := 0
var is_complete := false

## Rescue encounter state
var _is_rescue_encounter := false
var _rescue_npc_id: String = ""
var _rescue_npc = null
var _rescue_npc_alive := true
var _rescue_screen_col: int = -1
var _rescue_screen_row: int = -1

const ARENA_WIDTH := 320
const ARENA_HEIGHT := 240
const GROUND_Y := 216  # Ground level (near bottom of screen)
const TILE_SIZE := 16
const NPC_CENTER_BACK_POSITION := Vector2(160, 180)  # Center of arena, above ground


func _ready() -> void:
	print("[BanditEncounter] _ready() START")
	# Read threat level from GameManager meta (set before scene change)
	if GameManager.has_meta("bandit_encounter_threat"):
		threat_level = GameManager.get_meta("bandit_encounter_threat")
	print("[BanditEncounter] threat_level = %d" % threat_level)
	
	# Check for rescue encounter metadata
	_check_rescue_metadata()
	print("[BanditEncounter] is_rescue = %s" % str(_is_rescue_encounter))
	
	print("[BanditEncounter] creating background...")
	_create_background()
	print("[BanditEncounter] creating ground...")
	_create_ground()
	print("[BanditEncounter] creating platforms...")
	_create_platforms()
	print("[BanditEncounter] creating walls...")
	_create_walls()
	print("[BanditEncounter] spawning player...")
	_spawn_player()
	print("[BanditEncounter] spawning enemies...")
	_spawn_enemies()
	print("[BanditEncounter] creating hud...")
	_create_hud()
	
	# Spawn rescue NPC if this is a rescue encounter
	if _is_rescue_encounter:
		print("[BanditEncounter] spawning rescue NPC...")
		_spawn_rescue_npc()
	
	print("[BanditEncounter] _ready() COMPLETE. Children: %d" % get_child_count())


## --- Rescue Encounter Setup ---

func _check_rescue_metadata() -> void:
	## Check if GameManager has rescue metadata set by RescueEventManager.
	if not GameManager.has_meta("rescue_target_npc_id"):
		return
	
	_rescue_npc_id = GameManager.get_meta("rescue_target_npc_id")
	if _rescue_npc_id.is_empty():
		return
	
	_is_rescue_encounter = true
	
	# Read rescue-specific metadata
	if GameManager.has_meta("rescue_bandit_count"):
		threat_level = clampi(GameManager.get_meta("rescue_bandit_count"), 1, 5)
	
	if GameManager.has_meta("rescue_screen_col"):
		_rescue_screen_col = GameManager.get_meta("rescue_screen_col")
	if GameManager.has_meta("rescue_screen_row"):
		_rescue_screen_row = GameManager.get_meta("rescue_screen_row")


func _spawn_rescue_npc() -> void:
	## Instantiate the RescueEncounterNPC at center-back of the arena.
	var npc_scene := load("res://scenes/encounters/rescue_encounter_npc.tscn") as PackedScene
	if not npc_scene:
		push_warning("BanditEncounter: Could not load rescue_encounter_npc.tscn")
		return
	
	_rescue_npc = npc_scene.instantiate()
	if not _rescue_npc:
		push_warning("BanditEncounter: Failed to instantiate rescue NPC")
		return
	
	# Determine difficulty string from threat level
	var difficulty_str := _threat_to_difficulty(threat_level)
	
	# Configure the NPC
	_rescue_npc.position = NPC_CENTER_BACK_POSITION
	add_child(_rescue_npc)
	_rescue_npc.setup(_rescue_npc_id, difficulty_str)
	
	# Override health if explicitly set in metadata
	if GameManager.has_meta("rescue_npc_health"):
		var health: int = GameManager.get_meta("rescue_npc_health")
		_rescue_npc.max_health = health
		_rescue_npc.current_health = health
		if _rescue_npc._health_bar:
			_rescue_npc._health_bar.max_value = health
			_rescue_npc._health_bar.value = health
	
	# Connect to NPC killed signal
	_rescue_npc.npc_killed.connect(_on_rescue_npc_killed)
	_rescue_npc_alive = true


func _threat_to_difficulty(tier: int) -> String:
	match tier:
		1:
			return "easy"
		2:
			return "medium"
		3:
			return "hard"
		_:
			if tier >= 4:
				return "very_hard"
			return "easy"


func _on_rescue_npc_killed() -> void:
	## Called when the rescue NPC's health reaches zero (bandit or friendly fire).
	if is_complete:
		return
	
	_rescue_npc_alive = false
	is_complete = true
	rescue_failed.emit()
	
	# Trigger permadeath via RescueEventManager
	if not _rescue_npc_id.is_empty():
		var rescue_mgr = get_node_or_null("/root/RescueEventManager")
		if rescue_mgr:
			rescue_mgr._kill_npc(_rescue_npc_id)
	
	# Show failure UI and return to overworld
	_show_rescue_failed_ui()


func _show_rescue_failed_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 50
	add_child(ui)
	
	var panel := ColorRect.new()
	panel.color = Color(0.0, 0.0, 0.0, 0.7)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(panel)
	
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	
	var vbox := VBoxContainer.new()
	center.add_child(vbox)
	
	var title := Label.new()
	title.text = "RESCUE FAILED"
	title.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
	title.add_theme_font_size_override("font_size", 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var subtitle := Label.new()
	subtitle.text = "The NPC has been killed..."
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.5, 0.5))
	subtitle.add_theme_font_size_override("font_size", 10)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)
	
	await get_tree().create_timer(2.5).timeout
	_clear_rescue_metadata()
	_return_to_overworld()


func _show_rescue_success_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 50
	add_child(ui)
	
	var panel := ColorRect.new()
	panel.color = Color(0.0, 0.0, 0.0, 0.7)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(panel)
	
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	
	var vbox := VBoxContainer.new()
	center.add_child(vbox)
	
	var title := Label.new()
	title.text = "NPC RESCUED!"
	title.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3))
	title.add_theme_font_size_override("font_size", 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var subtitle := Label.new()
	subtitle.text = "The NPC is safe."
	subtitle.add_theme_color_override("font_color", Color(0.5, 0.8, 0.5))
	subtitle.add_theme_font_size_override("font_size", 10)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(subtitle)
	
	# Grant standard encounter rewards
	var stats := GameManager.player_stats
	if stats:
		stats.heal(GameConfig.BANDIT_ENCOUNTER_HEAL)
		stats.restore_ammo(GameConfig.BANDIT_ENCOUNTER_AMMO)
		var bonus_xp := GameConfig.BANDIT_ENCOUNTER_BASE_XP * threat_level
		var bonus_cash := GameConfig.BANDIT_ENCOUNTER_BASE_CASH * threat_level
		stats.add_xp(bonus_xp)
		stats.add_cash(bonus_cash)
	
	var rewards := Label.new()
	rewards.text = "+%d HP  +%d Ammo" % [GameConfig.BANDIT_ENCOUNTER_HEAL, GameConfig.BANDIT_ENCOUNTER_AMMO]
	rewards.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	rewards.add_theme_font_size_override("font_size", 10)
	rewards.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(rewards)
	
	AudioManager.play_sfx("coin")
	AudioManager.play_victory_then_playlist()
	
	await get_tree().create_timer(2.5).timeout
	_clear_rescue_metadata()
	_return_to_overworld()


func _clear_rescue_metadata() -> void:
	## Remove all rescue-related metadata from GameManager after encounter ends.
	if GameManager.has_meta("rescue_target_npc_id"):
		GameManager.remove_meta("rescue_target_npc_id")
	if GameManager.has_meta("rescue_npc_health"):
		GameManager.remove_meta("rescue_npc_health")
	if GameManager.has_meta("rescue_bandit_count"):
		GameManager.remove_meta("rescue_bandit_count")
	if GameManager.has_meta("rescue_screen_col"):
		GameManager.remove_meta("rescue_screen_col")
	if GameManager.has_meta("rescue_screen_row"):
		GameManager.remove_meta("rescue_screen_row")


## --- Arena Construction ---

func _create_background() -> void:
	## Dark alley background using Sprite2D (works correctly with Camera2D).
	var bg_img := Image.create(ARENA_WIDTH, ARENA_HEIGHT, false, Image.FORMAT_RGBA8)
	bg_img.fill(Color(0.15, 0.12, 0.2))
	var bg := Sprite2D.new()
	bg.name = "Background"
	bg.texture = ImageTexture.create_from_image(bg_img)
	bg.centered = false
	bg.position = Vector2.ZERO
	bg.z_index = -10
	add_child(bg)
	
	# Brick wall backdrop
	var wall_sprite := Sprite2D.new()
	var img := Image.create(ARENA_WIDTH, ARENA_HEIGHT - 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.3, 0.18, 0.14))
	# Brick pattern
	for y in range(0, ARENA_HEIGHT - 24, 8):
		for x in range(0, ARENA_WIDTH, 16):
			var offset := 8 if (y / 8) % 2 == 1 else 0
			var bx := x + offset
			if bx < ARENA_WIDTH:
				# Mortar lines
				for mx in range(mini(16, ARENA_WIDTH - bx)):
					if y < img.get_height():
						img.set_pixel(bx + mx, y, Color(0.2, 0.14, 0.1))
		for x in range(0, ARENA_WIDTH, 16):
			var offset := 8 if (y / 8) % 2 == 1 else 0
			var bx := x + offset
			if bx < ARENA_WIDTH and y < img.get_height():
				for vy in range(mini(8, img.get_height() - y)):
					img.set_pixel(bx, y + vy, Color(0.2, 0.14, 0.1))
	wall_sprite.texture = ImageTexture.create_from_image(img)
	wall_sprite.position = Vector2(ARENA_WIDTH * 0.5, (ARENA_HEIGHT - 24) * 0.5)
	wall_sprite.z_index = -5
	add_child(wall_sprite)


func _create_ground() -> void:
	var ground := StaticBody2D.new()
	ground.name = "Ground"
	ground.position = Vector2(ARENA_WIDTH * 0.5, GROUND_Y + TILE_SIZE * 0.5)
	ground.collision_layer = 4  # Ground layer
	add_child(ground)
	
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(ARENA_WIDTH, TILE_SIZE)
	col.shape = shape
	ground.add_child(col)
	
	# Visual
	var sprite := Sprite2D.new()
	var img := Image.create(ARENA_WIDTH, TILE_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.4, 0.35, 0.28))
	# Top edge highlight
	for x in range(ARENA_WIDTH):
		img.set_pixel(x, 0, Color(0.55, 0.5, 0.4))
	sprite.texture = ImageTexture.create_from_image(img)
	ground.add_child(sprite)


func _create_platforms() -> void:
	## 1-2 small platforms for tactical positioning.
	# Left platform
	_add_platform(Vector2(80, GROUND_Y - 48), 48.0)
	# Right platform (slightly higher)
	_add_platform(Vector2(240, GROUND_Y - 64), 48.0)


func _add_platform(pos: Vector2, width: float) -> void:
	var plat := StaticBody2D.new()
	plat.name = "Platform"
	plat.position = pos
	plat.collision_layer = 4
	add_child(plat)
	
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, 6.0)
	col.shape = shape
	col.one_way_collision = true
	plat.add_child(col)
	
	var sprite := Sprite2D.new()
	var img := Image.create(int(width), 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.45, 0.38, 0.3))
	for x in range(int(width)):
		img.set_pixel(x, 0, Color(0.55, 0.5, 0.4))
	sprite.texture = ImageTexture.create_from_image(img)
	plat.add_child(sprite)


func _create_walls() -> void:
	## Invisible walls on left and right edges.
	var wall_height := 240.0
	
	# Left wall
	var left := StaticBody2D.new()
	left.name = "LeftWall"
	left.position = Vector2(-4, ARENA_HEIGHT * 0.5)
	left.collision_layer = 4
	add_child(left)
	var lc := CollisionShape2D.new()
	var ls := RectangleShape2D.new()
	ls.size = Vector2(8, wall_height)
	lc.shape = ls
	left.add_child(lc)
	
	# Right wall
	var right := StaticBody2D.new()
	right.name = "RightWall"
	right.position = Vector2(ARENA_WIDTH + 4, ARENA_HEIGHT * 0.5)
	right.collision_layer = 4
	add_child(right)
	var rc := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(8, wall_height)
	rc.shape = rs
	right.add_child(rc)


func _spawn_player() -> void:
	## Load the player side-scroller scene.
	var player_scene := load("res://scenes/player_side_scroller.tscn") as PackedScene
	if player_scene:
		var player := player_scene.instantiate()
		player.position = Vector2(40, GROUND_Y - 16)
		add_child(player)
		print("[BanditEncounter] Player spawned at %s" % str(player.position))
		
		# Add camera as child of player (same pattern as level_street.tscn)
		var cam := Camera2D.new()
		cam.name = "Camera2D"
		cam.position = Vector2(0, -16)
		cam.zoom = Vector2(1.0, 1.0)
		cam.limit_left = 0
		cam.limit_top = 0
		cam.limit_right = ARENA_WIDTH
		cam.limit_bottom = ARENA_HEIGHT
		cam.position_smoothing_enabled = false
		player.add_child(cam)
		cam.make_current()
		print("[BanditEncounter] Camera added to player, current=%s, global_pos=%s" % [str(cam.is_current()), str(cam.global_position)])
		
		# Connect death signal
		if player.has_signal("died"):
			player.died.connect(_on_player_died)
	else:
		print("[BanditEncounter] ERROR: Could not load player scene!")
		push_warning("BanditEncounter: Could not load player scene")


func _spawn_enemies() -> void:
	## Spawn enemies based on threat level.
	var enemy_list: Array[String] = _get_enemy_composition()
	print("[BanditEncounter] Enemy composition: %s" % str(enemy_list))
	
	for i in enemy_list.size():
		var enemy_type: String = enemy_list[i]
		var enemy := _create_enemy(enemy_type)
		
		# If this type failed, try fallback types
		if not enemy:
			print("[BanditEncounter] Failed %s, trying fallback..." % enemy_type)
			for fallback in ["StreetBrute", "RiotEnforcer"]:
				enemy = _create_enemy(fallback)
				if enemy:
					enemy_type = fallback
					break
		
		if enemy:
			var spawn_x := 160.0 + i * 50.0
			var spawn_y := GROUND_Y - 24.0
			enemy.position = Vector2(spawn_x, spawn_y)
			
			add_child(enemy)
			enemies_alive += 1
			print("[BanditEncounter] Spawned %s at %s" % [enemy_type, str(enemy.position)])
			
			# Force large detection range so enemies always chase in the small arena
			if "detection_range" in enemy:
				enemy.detection_range = 400.0
			
			# Connect defeated signal
			if enemy.has_signal("defeated"):
				enemy.defeated.connect(_on_enemy_defeated)
		else:
			print("[BanditEncounter] ERROR: All fallbacks failed for slot %d" % i)
	
	# If still no enemies after retries, spawn a guaranteed StreetBrute manually
	if enemies_alive == 0:
		print("[BanditEncounter] No enemies spawned, forcing a StreetBrute")
		var forced := CharacterBody2D.new()
		var script_res = ResourceLoader.load("res://scripts/enemy/street_brute.gd")
		if script_res:
			forced.set_script(script_res)
		forced.name = "StreetBrute"
		forced.collision_layer = 2
		forced.collision_mask = 4
		var spr := Sprite2D.new()
		spr.name = "Sprite2D"
		spr.position = Vector2(0, -12)
		forced.add_child(spr)
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		col.position = Vector2(0, -12)
		var shape := RectangleShape2D.new()
		shape.size = Vector2(12, 24)
		col.shape = shape
		forced.add_child(col)
		var anim := AnimationPlayer.new()
		anim.name = "AnimationPlayer"
		forced.add_child(anim)
		forced.position = Vector2(200, GROUND_Y - 24.0)
		add_child(forced)
		enemies_alive = 1
		if forced.has_signal("defeated"):
			forced.defeated.connect(_on_enemy_defeated)


func _get_enemy_composition() -> Array[String]:
	var easy_pool: Array[String] = ["StreetBrute", "RazorHound", "SewerCrawler", "Flying01", "Magic01"]
	var normal_pool: Array[String] = ["StreetBrute", "RiotEnforcer", "RazorHound", "BoneSoldier", "SmokeMystic", "SewerCrawler", "Flying02", "Magic02"]
	var hard_pool: Array[String] = ["MolotovJuggler", "ChainWhipper", "MirrorPhantom", "FireballGunner", "MechHarpy", "RiotEnforcer", "Flying03", "Magic03"]
	var pool := normal_pool
	var count := randi_range(1, 3)
	
	match threat_level:
		1:
			pool = easy_pool
			count = randi_range(1, 2)
		2:
			pool = normal_pool
			count = 2
		3:
			pool = normal_pool + hard_pool
			count = randi_range(2, 3)
		4:
			pool = hard_pool
			count = 3
		5:
			pool = hard_pool
			count = randi_range(3, 4)
		_:
			pool = normal_pool
			count = randi_range(1, 3)
			
	var result: Array[String] = []
	for i in count:
		result.append(pool[randi() % pool.size()])
	return result


func _create_enemy(enemy_type: String) -> Node2D:
	var script_path: String
	match enemy_type:
		"StreetBrute":
			script_path = "res://scripts/enemy/street_brute.gd"
		"RiotEnforcer":
			script_path = "res://scripts/enemy/riot_enforcer.gd"
		"RazorHound":
			script_path = "res://scripts/enemy/razor_hound.gd"
		"FloatingWatcher":
			script_path = "res://scripts/enemy/floating_watcher.gd"
		"BoneSoldier":
			script_path = "res://scripts/enemy/bone_soldier.gd"
		"SmokeMystic":
			script_path = "res://scripts/enemy/smoke_mystic.gd"
		"SewerCrawler":
			script_path = "res://scripts/enemy/sewer_crawler.gd"
		"MolotovJuggler":
			script_path = "res://scripts/enemy/molotov_juggler.gd"
		"ChainWhipper":
			script_path = "res://scripts/enemy/chain_whipper.gd"
		"MirrorPhantom":
			script_path = "res://scripts/enemy/mirror_phantom.gd"
		"FireballGunner":
			script_path = "res://scripts/enemy/fireball_gunner.gd"
		"MechHarpy":
			script_path = "res://scripts/enemy/mech_harpy.gd"
		_:
			if enemy_type.begins_with("Flying"):
				script_path = "res://scripts/enemy/flying_enemy.gd"
			elif enemy_type.begins_with("Magic"):
				script_path = "res://scripts/enemy/magic_enemy.gd"
			else:
				return null
	
	var script_res = ResourceLoader.load(script_path)
	if script_res == null:
		push_warning("BanditEncounter: Failed to load enemy script: %s" % script_path)
		return null
	
	var enemy := CharacterBody2D.new()
	enemy.set_script(script_res)
	
	# Verify the script applied
	if enemy.get_script() == null:
		push_warning("BanditEncounter: Script didn't apply for %s" % enemy_type)
		enemy.queue_free()
		return null
	
	enemy.name = enemy_type
	enemy.collision_layer = 2
	enemy.collision_mask = 4
	if enemy_type.begins_with("Flying"):
		enemy.collision_mask = 0

	# Sprite
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -12)
	# Don't assign texture here — let _setup_sprite() in enemy_base.gd handle it
	enemy.add_child(sprite)
	
	# Collision
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	col.position = Vector2(0, -12)
	var shape := RectangleShape2D.new()
	var col_size := Vector2(12, 24)
	if enemy_type == "RazorHound" or enemy_type.begins_with("Flying"):
		col_size = Vector2(12, 12)
	shape.size = col_size
	col.shape = shape
	enemy.add_child(col)
	
	# AnimationPlayer (required by EnemyBase)
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	enemy.add_child(anim)
	
	return enemy


func _on_enemy_defeated(_xp: int, _cash: int) -> void:
	enemies_alive -= 1
	if enemies_alive <= 0 and not is_complete:
		if _is_rescue_encounter:
			_on_rescue_encounter_won()
		else:
			_on_encounter_won()


func _on_rescue_encounter_won() -> void:
	## All bandits defeated — check if NPC is still alive for rescue success.
	if not _rescue_npc_alive:
		return  # NPC already died, rescue_failed was already handled
	
	is_complete = true
	rescue_success.emit()
	encounter_won.emit()
	
	# Clear the rescue event from RescueEventManager
	if _rescue_screen_col >= 0 and _rescue_screen_row >= 0:
		var rescue_mgr = get_node_or_null("/root/RescueEventManager")
		if rescue_mgr:
			rescue_mgr.clear_rescue_event(_rescue_screen_col, _rescue_screen_row)
	
	# Reduce threat on the screen
	if _rescue_screen_col >= 0 and _rescue_screen_row >= 0:
		var current_threat := BanditInvasion.get_poi_threat(_rescue_screen_col, _rescue_screen_row)
		BanditInvasion.set_poi_threat(_rescue_screen_col, _rescue_screen_row, maxf(0.0, current_threat - GameConfig.BANDIT_ENCOUNTER_THREAT_REDUCTION))
	
	_show_rescue_success_ui()


func _on_encounter_won() -> void:
	is_complete = true
	encounter_won.emit()
	
	# Grant rewards
	var stats := GameManager.player_stats
	if stats:
		stats.heal(GameConfig.BANDIT_ENCOUNTER_HEAL)
		stats.restore_ammo(GameConfig.BANDIT_ENCOUNTER_AMMO)
		
		var enemy_count := _get_enemy_composition().size()
		var bonus_xp := GameConfig.BANDIT_ENCOUNTER_BASE_XP * enemy_count
		var bonus_cash := GameConfig.BANDIT_ENCOUNTER_BASE_CASH * enemy_count
		stats.add_xp(bonus_xp)
		stats.add_cash(bonus_cash)
	
	# Reduce threat on the screen where the encounter was triggered
	if GameManager.has_meta("bandit_encounter_col") and GameManager.has_meta("bandit_encounter_row"):
		var col: int = GameManager.get_meta("bandit_encounter_col")
		var row: int = GameManager.get_meta("bandit_encounter_row")
		var current_threat := BanditInvasion.get_poi_threat(col, row)
		BanditInvasion.set_poi_threat(col, row, maxf(0.0, current_threat - GameConfig.BANDIT_ENCOUNTER_THREAT_REDUCTION))
	
	AudioManager.play_sfx("coin")
	AudioManager.play_victory_then_playlist()
	
	# Show victory message then return to overworld
	_show_victory_ui()


func _show_victory_ui() -> void:
	var ui := CanvasLayer.new()
	ui.layer = 50
	add_child(ui)
	
	var panel := ColorRect.new()
	panel.color = Color(0.0, 0.0, 0.0, 0.7)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(panel)
	
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	
	var vbox := VBoxContainer.new()
	center.add_child(vbox)
	
	var title := Label.new()
	title.text = "VICTORY!"
	title.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3))
	title.add_theme_font_size_override("font_size", 16)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)
	
	var rewards := Label.new()
	rewards.text = "+%d HP  +%d Ammo" % [GameConfig.BANDIT_ENCOUNTER_HEAL, GameConfig.BANDIT_ENCOUNTER_AMMO]
	rewards.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	rewards.add_theme_font_size_override("font_size", 10)
	rewards.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(rewards)
	
	# Auto-return to overworld after a brief delay
	await get_tree().create_timer(2.0).timeout
	_return_to_overworld()


func _on_player_died() -> void:
	if is_complete:
		return
	is_complete = true
	encounter_lost.emit()
	
	# Show defeat and return to overworld (no permanent penalty beyond lost HP)
	var ui := CanvasLayer.new()
	ui.layer = 50
	add_child(ui)
	
	var panel := ColorRect.new()
	panel.color = Color(0.0, 0.0, 0.0, 0.7)
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(panel)
	
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.add_child(center)
	
	var label := Label.new()
	label.text = "DEFEATED"
	label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
	label.add_theme_font_size_override("font_size", 16)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(label)
	
	await get_tree().create_timer(2.0).timeout
	_clear_rescue_metadata()
	_return_to_overworld()


func _return_to_overworld() -> void:
	GameManager.change_scene(GameConfig.SCENE_OVERWORLD)


func _create_hud() -> void:
	## Minimal HUD showing encounter type and flee hint.
	var hud := CanvasLayer.new()
	hud.name = "EncounterHUD"
	hud.layer = 10
	add_child(hud)
	
	var title := Label.new()
	if _is_rescue_encounter:
		title.text = "⚔ RESCUE ENCOUNTER ⚔"
		title.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	else:
		title.text = "⚔ BANDIT ENCOUNTER ⚔"
		title.add_theme_color_override("font_color", Color(1.0, 0.3, 0.2))
	title.add_theme_font_size_override("font_size", 8)
	title.position = Vector2(90, 4)
	title.z_index = 20
	hud.add_child(title)
	
	var flee_hint := Label.new()
	flee_hint.text = "[ESC] Flee"
	flee_hint.add_theme_color_override("font_color", Color(0.6, 0.6, 0.7))
	flee_hint.add_theme_font_size_override("font_size", 6)
	flee_hint.position = Vector2(4, ARENA_HEIGHT - 14)
	flee_hint.z_index = 20
	hud.add_child(flee_hint)


func _unhandled_input(event: InputEvent) -> void:
	# Allow fleeing the encounter with Escape
	if event.is_action_pressed("pause") and not is_complete:
		_clear_rescue_metadata()
		_return_to_overworld()
