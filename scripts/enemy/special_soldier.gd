class_name SpecialSoldier
extends EnemyBase
## Flexible data-driven specialized soldier class supporting 100 variations.

@export var soldier_type := "Vanguard Infantry"

# Archetype configurations loading based on type
var attack_type := "two_machine_guns" # "two_machine_guns", "freeze_ray", "hammer_throw", "cinder_slam", "elite"
var fire_rate := 1.2
var fire_timer := 0.0
var original_modulate := Color(1.0, 1.0, 1.0)

# Projectile preload
const ProjectileScene = preload("res://scripts/combat/special_projectile.gd")

func _ready() -> void:
	super._ready()
	_load_database_entry()
	current_health = health
	self.modulate = original_modulate

func _load_database_entry() -> void:
	var db = _get_database()
	if db.has(soldier_type):
		var entry = db[soldier_type]
		health = entry.get("hp", 3)
		damage = entry.get("dmg", 1)
		move_speed = entry.get("speed", 48.0)
		xp_reward = entry.get("xp", 15)
		cash_reward = entry.get("cash", 10)
		attack_type = entry.get("attack", "two_machine_guns")
		original_modulate = entry.get("color", Color(0.4, 0.5, 1.0))
		fire_rate = entry.get("fire_rate", 1.2)
	else:
		# Fallback to standard Trooper settings
		health = 3
		damage = 1
		move_speed = 48.0
		xp_reward = 15
		cash_reward = 10
		attack_type = "two_machine_guns"
		original_modulate = Color(0.2, 0.4, 0.8)
		fire_rate = 1.2

func _ai_behavior(delta: float) -> void:
	var player := _find_player()
	if not player:
		_idle_patrol(delta)
		return
	
	var dist := global_position.distance_to(player.global_position)
	if dist <= detection_range:
		# Always look at player
		var dir := sign(player.global_position.x - global_position.x)
		if dir != 0:
			_patrol_dir = dir
			
		if dist <= attack_range:
			velocity.x = 0.0
			fire_timer += delta
			if fire_timer >= fire_rate:
				fire_timer = 0.0
				_execute_special_ability(player)
		else:
			var dir_to_player = sign(player.global_position.x - global_position.x)
			velocity.x = dir_to_player * move_speed
	else:
		_idle_patrol(delta)

func _execute_special_ability(player: Node2D) -> void:
	var scene_root := get_tree().current_scene
	if not scene_root:
		return
		
	var spawn_pos = global_position + Vector2(0, -12)
	var dir_to_player = (player.global_position - spawn_pos).normalized()
	if dir_to_player == Vector2.ZERO:
		dir_to_player = Vector2.LEFT if sprite.flip_h else Vector2.RIGHT

	match attack_type:
		"two_machine_guns":
			# Rapid twin burst (4 shots)
			AudioManager.play_sfx("attack")
			for i in range(4):
				var bullet := Area2D.new()
				bullet.set_script(ProjectileScene)
				scene_root.add_child(bullet)
				bullet.global_position = spawn_pos + Vector2(randf_range(-4, 4), randf_range(-4, 4))
				bullet.setup(0, dir_to_player, damage, 300.0) # Type 0 = DUAL_BULLET
				await get_tree().create_timer(0.08).timeout
				
		"freeze_ray":
			# Ice ray shot
			AudioManager.play_sfx("attack")
			var freeze_proj := Area2D.new()
			freeze_proj.set_script(ProjectileScene)
			scene_root.add_child(freeze_proj)
			freeze_proj.global_position = spawn_pos
			freeze_proj.setup(1, dir_to_player, damage, 200.0) # Type 1 = FREEZE_RAY
			
		"hammer_throw":
			# Iron hammer toss (lobbed trajectory)
			AudioManager.play_sfx("hit")
			var hammer := Area2D.new()
			hammer.set_script(ProjectileScene)
			scene_root.add_child(hammer)
			hammer.global_position = spawn_pos
			hammer.setup(2, dir_to_player, damage, 180.0) # Type 2 = IRON_HAMMER
			
		"cinder_slam":
			# Gigantic Cinder Block Hammer
			AudioManager.play_sfx("hit")
			var cinder := Area2D.new()
			cinder.set_script(ProjectileScene)
			scene_root.add_child(cinder)
			cinder.global_position = spawn_pos
			cinder.setup(3, dir_to_player, damage, 150.0) # Type 3 = CINDER_HAMMER
			
		"elite":
			# Cyclical elite power: randomly choose one of the three special attacks
			var choice = randi() % 3
			if choice == 0:
				attack_type = "two_machine_guns"
			elif choice == 1:
				attack_type = "freeze_ray"
			else:
				attack_type = "hammer_throw"
			_execute_special_ability(player)
			attack_type = "elite"

func _get_database() -> Dictionary:
	var db = {}
	
	# Group 1: Frontline Enforcers (Two Machine Guns)
	var vipers = [
		"Vanguard Infantry", "Strike Trooper", "Alley Guard", "Range Guard", "Neo-Enforcer",
		"Desert Ranger", "Jungle Ranger", "Laser Specialist", "Comms Officer", "Toxo-Guard",
		"Flak-Gunner", "Frag-Grenadier", "Heat-Trooper", "Hazard-Trooper", "Heavy Gunner",
		"Shock Trooper", "Recruit Infantry", "Section Leader", "Night Stalker", "Aero Guard"
	]
	var viper_colors = [
		Color(0.2, 0.4, 0.8), Color(0.1, 0.3, 0.7), Color(1.0, 0.5, 0.0), Color(0.4, 0.4, 0.4), Color(0.5, 0.8, 1.0),
		Color(0.9, 0.8, 0.5), Color(0.2, 0.6, 0.2), Color(0.8, 0.2, 0.2), Color(0.6, 0.3, 0.8), Color(0.5, 0.9, 0.2),
		Color(0.3, 0.5, 0.7), Color(0.9, 0.3, 0.1), Color(1.0, 0.2, 0.2), Color(0.4, 0.9, 0.4), Color(0.1, 0.1, 0.1),
		Color(0.2, 0.2, 0.2), Color(0.3, 0.5, 0.9), Color(0.1, 0.4, 0.9), Color(0.05, 0.1, 0.3), Color(0.4, 0.6, 0.9)
	]
	for i in range(vipers.size()):
		db[vipers[i]] = {
			"hp": 3, "dmg": 1, "speed": 48.0, "xp": 15, "cash": 10,
			"attack": "two_machine_guns", "color": viper_colors[i], "fire_rate": 1.2
		}
		
	# Group 2: Frost Commandos (Freeze Ray)
	var commandos = [
		"Snow Serpent", "Ice Raider", "Snow Wolf", "Frostbite", "Alpine Skier",
		"Sub-Zero Patrol", "Ice Barrier", "Windchill", "Dee-Jay", "Polar Sentry",
		"Glacial Vanguard", "Cryo-Trooper", "Permafrost Guard", "Blizzard Scout", "Cold Front",
		"Avalanche Guard", "Tundra Stalker", "Ice Storm", "Sleet Specialist", "Boreas Guard"
	]
	for c in commandos:
		db[c] = {
			"hp": 4, "dmg": 1, "speed": 40.0, "xp": 18, "cash": 12,
			"attack": "freeze_ray", "color": Color(0.7, 0.9, 1.0), "fire_rate": 1.5
		}
		
	# Group 3: Heavy Iron Throwers (Hammer Throw/Toss)
	var throwers = [
		"Metal-Head", "Mercenary Major", "Salvo Demolisher", "Tactical Bullhorn", "Heavy Duty",
		"Roadblock", "Gung-Ho", "Leatherneck", "Rock 'n Roll", "Fast Draw",
		"Backblast", "Steam Roller", "Tollbooth", "Hardtop", "Wild Bill",
		"Crankcase", "Grand Slam", "Short-Fuse", "Barricade", "Grid-Iron"
	]
	for t in throwers:
		db[t] = {
			"hp": 3, "dmg": 2, "speed": 44.0, "xp": 16, "cash": 11,
			"attack": "hammer_throw", "color": Color(0.7, 0.7, 0.7), "fire_rate": 1.4
		}
		
	# Group 4: Cinder Smasher (Gigantic Cinder Block Hammers)
	var smashers = [
		"Iron Mask", "Iron Grenadier", "Iron Anvil", "Road Pig Thug", "Thrasher",
		"Ripper", "Torch Arsonist", "Buzzer Thug", "Shadow Zandar", "Zartan Disguise",
		"Wild Poacher", "Hydro-Vanguard", "Cyber-Vanguard", "Techno-Builder", "Marine Anchor",
		"Bio-Vanguard", "Sledgehammer Vanguard", "Cinder Sentry", "Mason Vanguard", "Goliath Smasher"
	]
	for s in smashers:
		db[s] = {
			"hp": 5, "dmg": 3, "speed": 35.0, "xp": 22, "cash": 15,
			"attack": "cinder_slam", "color": Color(0.5, 0.5, 0.5), "fire_rate": 2.0
		}
		
	# Group 5: Elite Command (Elite Archetype)
	var elites = [
		"Grand Commander", "Intel Duchess", "Shadow Assassin", "Saboteur Firefly", "Mad Chemist",
		"Crimson Twin Right", "Crimson Twin Left", "Emperor Vanguard", "Silver Skull Assassin", "Chrome Steel Trooper",
		"Deadeye Marksman", "Acrobatic Flyer", "Bombstriker", "Zanya Outlaw", "Monkeywrench Thug",
		"Shadow Tracker", "Blade Master Sartina", "Primeval Priestess", "Serpent Leader", "Winged Enforcer"
	]
	var elite_colors = [
		Color(0.2, 0.5, 1.0), Color(0.1, 0.1, 0.1), Color(0.9, 0.9, 0.9), Color(0.4, 0.5, 0.4), Color(0.8, 0.7, 0.9),
		Color(0.8, 0.1, 0.1), Color(0.8, 0.1, 0.1), Color(0.9, 0.8, 0.2), Color(0.9, 0.1, 0.1), Color(0.8, 0.9, 0.9),
		Color(0.2, 0.2, 0.2), Color(0.5, 0.5, 0.5), Color(0.9, 0.4, 0.2), Color(0.7, 0.3, 0.7), Color(0.6, 0.4, 0.2),
		Color(0.3, 0.3, 0.3), Color(0.9, 0.2, 0.6), Color(0.5, 0.1, 0.6), Color(0.2, 0.8, 0.2), Color(0.4, 0.2, 0.5)
	]
	for i in range(elites.size()):
		db[elites[i]] = {
			"hp": 6, "dmg": 2, "speed": 60.0, "xp": 30, "cash": 25,
			"attack": "elite", "color": elite_colors[i], "fire_rate": 1.0
		}
		
	return db
