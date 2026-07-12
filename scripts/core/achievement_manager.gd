extends Node
## Manages 10,000 unique Rockstar Achievements and data-driven achievements.
## Autoloaded as AchievementManager.

signal achievement_unlocked(index: int, name: String, desc: String)

## Emitted when a data-driven achievement is unlocked.
signal achievement_def_unlocked(id: String)

## Emitted when progress is made on a multi-step achievement.
signal achievement_progress(id: String, current: int, target: int)

# --- Data-driven achievement system ---
## All loaded achievement definitions keyed by id.
var definitions: Dictionary = {}

## Unlock state for data-driven achievements: id -> bool.
var unlocked: Dictionary = {}

## Progress tracking for multi-step achievements: id -> int.
var progress: Dictionary = {}

## Timestamps for when data-driven achievements were unlocked: id -> String (ISO datetime).
var unlock_timestamps: Dictionary = {}

const ACHIEVEMENTS_DATA_PATH := "res://data/achievements/"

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
	
	# Load data-driven achievement definitions
	_load_definitions()
	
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
		"total_jumps": total_jumps,
		"def_unlocked": unlocked.duplicate(),
		"def_progress": progress.duplicate(),
		"def_timestamps": unlock_timestamps.duplicate(),
	}


func load_save_data(data: Dictionary) -> void:
	unlocked_achievements.clear()
	var list = data.get("unlocked", [])
	for val in list:
		unlocked_achievements[int(val)] = true
	enemies_killed = data.get("enemies_killed", 0)
	total_cash_earned = data.get("total_cash_earned", 0)
	total_jumps = data.get("total_jumps", 0)
	
	# Restore data-driven achievement state
	unlocked.clear()
	var def_unlocked = data.get("def_unlocked", {})
	for key in def_unlocked.keys():
		unlocked[str(key)] = true
	
	progress.clear()
	var def_progress = data.get("def_progress", {})
	for key in def_progress.keys():
		progress[str(key)] = int(def_progress[key])
	
	# Restore timestamps (old saves without timestamps gracefully default to empty)
	unlock_timestamps.clear()
	var def_timestamps = data.get("def_timestamps", {})
	for key in def_timestamps.keys():
		unlock_timestamps[str(key)] = str(def_timestamps[key])


# ---------------------------------------------------------------------------
# Data-Driven Achievement System
# ---------------------------------------------------------------------------

## Loads all AchievementDefinition resources from the data directory.
func _load_definitions() -> void:
	var dir := DirAccess.open(ACHIEVEMENTS_DATA_PATH)
	if not dir:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var path := ACHIEVEMENTS_DATA_PATH + file_name
			var res := load(path)
			if res is Resource and res.get("id") != null:
				definitions[res.id] = res
		file_name = dir.get_next()
	dir.list_dir_end()


## Checks if a data-driven achievement's condition is met and unlocks it.
func check_achievement(id: String) -> void:
	if not definitions.has(id):
		return
	if is_unlocked(id):
		return
	var def = definitions[id]
	if _evaluate_condition(def):
		unlock_def(id)


## Unlocks a data-driven achievement by id.
func unlock_def(id: String) -> void:
	if not definitions.has(id):
		return
	if unlocked.has(id):
		return
	unlocked[id] = true
	unlock_timestamps[id] = Time.get_datetime_string_from_system()
	var def = definitions[id]
	achievement_def_unlocked.emit(id)
	
	# Award red orbs if applicable
	if def.reward_red_orbs > 0:
		var stats := GameManager.player_stats
		if stats and "red_orbs" in stats:
			stats.red_orbs += def.reward_red_orbs
	
	# Autosave
	SaveManager.save_game()


## Returns the current progress value for a multi-step achievement.
func get_progress(id: String) -> int:
	return progress.get(id, 0)


## Sets progress for a multi-step achievement and emits signal.
func set_progress(id: String, value: int) -> void:
	if not definitions.has(id):
		return
	if is_unlocked(id):
		return
	var def = definitions[id]
	var old_value: int = progress.get(id, 0)
	if value <= old_value:
		return
	progress[id] = value
	achievement_progress.emit(id, value, def.condition_value)
	
	# Check if progress meets the target
	if value >= def.condition_value:
		unlock_def(id)


## Returns all achievements in a given category.
func get_all_by_category(cat: String) -> Array:
	var result: Array = []
	for def in definitions.values():
		if def.category == cat:
			result.append(def)
	return result


## Returns true if a data-driven achievement is unlocked.
func is_unlocked(id: String) -> bool:
	return unlocked.has(id)


## Evaluates the condition for a given achievement definition.
func _evaluate_condition(def) -> bool:
	match def.condition_type:
		"flag":
			return _check_flag_condition(def)
		"count":
			return _check_count_condition(def)
		"threshold":
			return _check_threshold_condition(def)
		"compound":
			return _check_compound_condition(def)
	return false


func _check_flag_condition(def) -> bool:
	var story_mgr = get_node_or_null("/root/StoryManager")
	if story_mgr and story_mgr.has_method("has_flag"):
		return story_mgr.has_flag(def.condition_target)
	return false


func _check_count_condition(def) -> bool:
	var current := get_progress(def.id)
	return current >= def.condition_value


func _check_threshold_condition(def) -> bool:
	# Check relationship values
	if def.condition_target.begins_with("relationship_"):
		var npc_id = def.condition_target.trim_prefix("relationship_")
		if npc_id == "any":
			# Check if any NPC is at or above the threshold
			for key in RelationshipTracker._relationships.keys():
				if RelationshipTracker.get_relationship(key) >= def.condition_value:
					return true
			return false
		var value: int = RelationshipTracker.get_relationship(npc_id)
		return value >= def.condition_value
	# Check cat rescue count
	if def.condition_target == "cats_rescued":
		var park_mgr = get_node_or_null("/root/ParkRestorationManager")
		if park_mgr:
			return park_mgr.rescued_cats.size() >= def.condition_value
	# Check secrets found
	if def.condition_target == "secrets_found":
		if GameManager.has_meta("discovered_secrets"):
			var secrets: Array = GameManager.get_meta("discovered_secrets")
			return secrets.size() >= def.condition_value
	return false


func _check_compound_condition(def) -> bool:
	# Compound conditions use condition_target as a semicolon-separated list
	# Format: "type:target:value;type:target:value"
	var parts = def.condition_target.split(";")
	for part in parts:
		var tokens = part.split(":")
		if tokens.size() < 2:
			return false
		var sub_type = tokens[0].strip_edges()
		var sub_target = tokens[1].strip_edges()
		var sub_value = int(tokens[2].strip_edges()) if tokens.size() > 2 else 1
		
		var _AchievementDef = preload("res://scripts/core/achievement_definition.gd")
		var sub_def = _AchievementDef.new()
		sub_def.id = def.id
		sub_def.condition_type = sub_type
		sub_def.condition_target = sub_target
		sub_def.condition_value = sub_value
		
		if not _evaluate_condition(sub_def):
			return false
	return true


## Returns the unlock timestamp for a data-driven achievement, or "" if not recorded.
func get_unlock_timestamp(id: String) -> String:
	return unlock_timestamps.get(id, "")


## Formats an ISO datetime string to a human-readable "Mon DD, YYYY" format.
## Returns "—" if the timestamp is empty or invalid.
static func format_timestamp_display(iso_string: String) -> String:
	if iso_string.is_empty():
		return "\u2014"  # em-dash
	# ISO format: "YYYY-MM-DDTHH:MM:SS" or "YYYY-MM-DD HH:MM:SS"
	var date_part := iso_string.substr(0, 10)  # "YYYY-MM-DD"
	var parts := date_part.split("-")
	if parts.size() < 3:
		return "\u2014"
	var year := parts[0]
	var month_num := int(parts[1])
	var day := int(parts[2])
	var month_names := ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"]
	if month_num < 1 or month_num > 12:
		return "\u2014"
	return "%s %d, %s" % [month_names[month_num - 1], day, year]
