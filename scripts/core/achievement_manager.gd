extends Node
## Manages 10,000 unique Rockstar Achievements.
## Autoloaded as AchievementManager.

signal achievement_unlocked(index: int, name: String, desc: String)

const ADJECTIVES: Array[String] = [
	"Neon", "Metal", "Heavy", "Sonic", "Thunder", "Infernal", "Savage", "Electric", "Wild", "Brutal",
	"Acid", "Midnight", "Raging", "Shadow", "Chrome", "Golden", "Iron", "Voodoo", "Cyber", "Speed",
	"Spitfire", "Hellfire", "Glory", "Star", "Doom", "Pagan", "Steel", "Cryptic", "Chaos", "Abyssal",
	"Toxic", "Reckless", "Blood", "Leather", "Overdrive", "Crimson", "Molten", "Deadly", "Phantom", "Screaming"
]

const NOUNS: Array[String] = [
	"Riff", "Scream", "Shredder", "Guitar", "Drum", "Solo", "Crowd", "Stage", "Flame", "Viper",
	"Beast", "Rebel", "Daemon", "Thunder", "Lightning", "Anarchy", "Void", "Riot", "Vortex", "Slayer",
	"Warrior", "Legend", "God", "Demon", "Specter", "Whip", "Fang", "Blade", "Hazard", "Prowler",
	"Tornado", "Dynamo", "Engine", "Hammer", "Bullet", "Thrash", "Rhythm", "Metalhead", "Vampire", "Phantom"
]

const SUFFIXES: Array[String] = [
	"of Doom", "of Fire", "of Death", "of the Abyss", "of the Night", "on Stage", "in Hell", "the Great",
	"the Savage", "the Electric", "the Unstoppable", "the Legend", "of Anarchy", "of Metal", "the Destroyer",
	"of Mayhem", "of the Damned", "the Headbanger", "the Thrash Lord", "of Overdrive"
]

# Dictionary of unlocked achievement index -> bool
var unlocked_achievements: Dictionary = {}

# Custom tracking stats
var enemies_killed := 0
var total_cash_earned := 0
var total_jumps := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
	
	# Delay binding to player stats to ensure it's loaded
	call_deferred("_setup_player_stats_listener")


func _setup_player_stats_listener() -> void:
	if GameManager.player_stats:
		_connect_player_stats(GameManager.player_stats)
	else:
		# Fallback: keep checking when node is added
		pass


func _on_node_added(node: Node) -> void:
	if node is PlayerStats:
		_connect_player_stats(node)
	elif node is EnemyBase:
		node.defeated.connect(_on_enemy_defeated.bind(node))


func _connect_player_stats(stats: PlayerStats) -> void:
	if not stats.level_up.is_connected(_on_player_level_up):
		stats.level_up.connect(_on_player_level_up)
	if not stats.stats_changed.is_connected(_on_player_stats_changed):
		stats.stats_changed.connect(_on_player_stats_changed)


func _input(event: InputEvent) -> void:
	# Debug quick-unlock with U key
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_U:
			unlock_random_achievement()
		elif event.keycode == KEY_C:
			# Jump count triggers (optional)
			pass
	
	# Track jumps to reward jump achievements!
	if event.is_action_pressed("jump"):
		total_jumps += 1
		if total_jumps % 10 == 0:
			# Every 10 jumps unlock a rockstar movement achievement!
			var ach_idx := 5000 + (total_jumps / 10)
			unlock_achievement(ach_idx)


func _on_player_level_up(new_level: int) -> void:
	# Level up unlocks a special rockstar level achievement!
	var ach_idx := 1000 + new_level
	unlock_achievement(ach_idx)


func _on_enemy_defeated(_xp: int, _cash: int, _enemy: Node) -> void:
	enemies_killed += 1
	# Check kill achievements (range 2000-2999)
	var ach_idx := 2000 + enemies_killed
	unlock_achievement(ach_idx)


func _on_player_stats_changed() -> void:
	var stats := GameManager.player_stats
	if not stats:
		return
	
	# Track cash achievement thresholds (range 3000-3999)
	if stats.cash > total_cash_earned:
		total_cash_earned = stats.cash
		var cash_step := stats.cash / 100
		if cash_step > 0:
			var ach_idx := 3000 + cash_step
			unlock_achievement(ach_idx)
	
	# Track inventory items count (range 4000-4099)
	var items_count := stats.inventory.size()
	if items_count > 0:
		var ach_idx := 4000 + items_count
		unlock_achievement(ach_idx)


func unlock_achievement(index: int, force_major: bool = false) -> void:
	if index < 0 or index >= 10000:
		return
	if unlocked_achievements.has(index):
		return
	
	unlocked_achievements[index] = true
	var ach_name := get_achievement_name(index)
	var ach_desc := get_achievement_desc(index)
	var major := force_major or is_major_achievement(index)
	
	achievement_unlocked.emit(index, ach_name, ach_desc)
	
	# Only show the full celebration for major achievements
	if major:
		var celebration := get_node_or_null("/root/AchievementCelebration")
		if celebration:
			celebration.celebrate(ach_name, ach_desc)
	
	# Autosave
	SaveManager.save_game()


## Returns true if an achievement index qualifies as a major (celebrated) achievement.
func is_major_achievement(index: int) -> bool:
	# 1000-1999: Level-up — always major
	if index >= 1000 and index < 2000:
		return true
	
	# 2000-2999: Kill count — major at milestones (10, 25, 50, 100, then every 100)
	if index >= 2000 and index < 3000:
		var kill_count := index - 2000
		return kill_count in [10, 25, 50, 100] or (kill_count > 100 and kill_count % 100 == 0)
	
	# 3000-3999: Cash thresholds — major at every 500 cash (steps of 5+)
	if index >= 3000 and index < 4000:
		var cash_step := index - 3000
		return cash_step % 5 == 0  # Every 500 cash
	
	# 4000-4099: Inventory items — major only for first item
	if index >= 4000 and index < 4100:
		return index == 4001  # First item pickup
	
	# 5000+: Jump count — major at milestones (100, 500, 1000 jumps)
	if index >= 5000:
		var jump_tens := index - 5000
		return jump_tens in [10, 50, 100]  # 100, 500, 1000 jumps
	
	# Everything else (including random unlocks via debug key) — minor
	return false


func unlock_random_achievement() -> void:
	# Find an achievement that hasn't been unlocked yet
	var tries := 0
	while tries < 100:
		var rand_idx := randi() % 10000
		if not unlocked_achievements.has(rand_idx):
			unlock_achievement(rand_idx, true)  # Force major for debug
			return
		tries += 1
	# If random fails, unlock first available
	for i in 10000:
		if not unlocked_achievements.has(i):
			unlock_achievement(i, true)
			return


func get_achievement_name(index: int) -> String:
	var adj := ADJECTIVES[(index * 7 + 13) % ADJECTIVES.size()]
	var noun := NOUNS[(index * 17 + 5) % NOUNS.size()]
	var suffix := SUFFIXES[(index * 31 + 3) % SUFFIXES.size()]
	return "🎸 %s %s %s 🎸" % [adj, noun, suffix]


func get_achievement_desc(index: int) -> String:
	return "Legendary Rockstar Milestone #%d! Keep rocking!" % (index + 1)


func get_save_data() -> Dictionary:
	var list: Array[int] = []
	for key in unlocked_achievements.keys():
		list.append(key)
	return {
		"unlocked": list,
		"enemies_killed": enemies_killed,
		"total_cash_earned": total_cash_earned,
		"total_jumps": total_jumps
	}


func load_save_data(data: Dictionary) -> void:
	unlocked_achievements.clear()
	var list = data.get("unlocked", [])
	for val in list:
		unlocked_achievements[int(val)] = true
	enemies_killed = data.get("enemies_killed", 0)
	total_cash_earned = data.get("total_cash_earned", 0)
	total_jumps = data.get("total_jumps", 0)
