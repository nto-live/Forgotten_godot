extends Node
## Handles saving and loading full game state.
## See docs/design/save-system.md for the complete schema.

const SAVE_PATH := "user://savegame.json"
const SAVE_VERSION := 3

var destroyer_broken := false


# ---------------------------------------------------------------------------
# Save
# ---------------------------------------------------------------------------

func save_game() -> void:
	var stats := GameManager.player_stats
	if not stats:
		return

	# Mid-leg save restriction: refuse save inside a leg unless the player
	# is overlapping a Marker2D with is_save_point metadata set to true.
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.is_in_leg():
		if not _player_at_save_point():
			var dialogue_ui = get_node_or_null("/root/DialogueUI")
			if dialogue_ui and dialogue_ui.has_method("show_message"):
				dialogue_ui.show_message("Cannot save here. Find a save point to record your progress.")
			push_warning("SaveManager: Save refused — player is inside a leg without a save point.")
			return
	
	var data := {
		"version": SAVE_VERSION,
		"save_version": SAVE_VERSION,
		"timestamp": Time.get_datetime_string_from_system(),
		"player": _gather_player_data(stats),
		"overworld": _gather_overworld_data(),
		"quests": _gather_quest_data(),
		"relationships": _gather_relationship_data(),
		"sabbatical": _gather_sabbatical_data(),
		"dog": _gather_dog_data(),
		"stats_tracking": _gather_stats_tracking(),
		# v2 multi-region fields
		"active_region_id": _gather_active_region_id(),
		"active_leg_id": _gather_active_leg_id(),
		"region_state": _gather_region_state(),
		"leg_state": _gather_leg_state(),
		"npc_state": _gather_npc_state(),
		"recruited_allies": _gather_recruited_allies(),
		"vehicle_state": _gather_vehicle_state(),
		"dead_npcs": _gather_dead_npcs(),
		"destroyer_broken": destroyer_broken,
		"achievements": AchievementManager.get_save_data() if has_node("/root/AchievementManager") else {},
		"win_state": _gather_win_state(),
	}
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data, "\t"))
		file.close()
	else:
		push_warning("SaveManager: Failed to write save file.")


func _gather_player_data(stats: PlayerStats) -> Dictionary:
	var sabbatical := _get_sabbatical_node()
	return {
		"level": stats.level,
		"xp": stats.xp,
		"xp_to_next_level": stats.xp_to_next_level,
		"life": stats.life,
		"max_life": stats.max_life,
		"ammo": stats.ammo,
		"max_ammo": stats.max_ammo,
		"cash": stats.cash,
		"inventory": stats.inventory.duplicate(),
		"abilities": stats.abilities.duplicate(),
		"has_flour_bag": stats.has_flour_bag,
		"equipped_weapon": stats.equipped_weapon if "equipped_weapon" in stats else "fists",
		"has_machine_gun": sabbatical.machine_gun_unlocked if sabbatical else false,
		"machine_gun_ammo": sabbatical.machine_gun_ammo if sabbatical else 0,
	}


func _gather_overworld_data() -> Dictionary:
	var overworld_data := {
		"player_position": {"x": 0.0, "y": 0.0},
		"player_grid_cell": {"col": 0, "row": 0},
		"cleared_pois": [],
		"poi_threat_levels": {},
		"collected_overworld_items": GameManager.collected_overworld_items.duplicate(),
		"collected_defensive_items": GameManager.collected_defensive_items.duplicate(),
		"wasteland_entrance_screen": {
			"col": GameManager.get_meta("wasteland_entrance_screen").x if GameManager.has_meta("wasteland_entrance_screen") else 0,
			"row": GameManager.get_meta("wasteland_entrance_screen").y if GameManager.has_meta("wasteland_entrance_screen") else 2
		}
	}
	
	# Try to get overworld state from the current scene
	var tree := get_tree()
	if tree and tree.current_scene and tree.current_scene.has_method("_check_screen_edge"):
		var overworld := tree.current_scene
		if "player" in overworld and overworld.player:
			overworld_data["player_position"] = {
				"x": overworld.player.position.x,
				"y": overworld.player.position.y,
			}
		if "current_screen" in overworld:
			overworld_data["player_grid_cell"] = {
				"col": overworld.current_screen.x,
				"row": overworld.current_screen.y,
			}
	
	# Gather threat levels and cleared POIs from BanditInvasion
	overworld_data["poi_threat_levels"] = BanditInvasion._threat_levels.duplicate()
	
	# POIs that have been cleared (threat set to 0 via on_poi_cleared)
	var cleared: Array = []
	for key in BanditInvasion._threat_levels.keys():
		if BanditInvasion._threat_levels[key] == 0.0:
			cleared.append(key)
	overworld_data["cleared_pois"] = cleared
	
	return overworld_data


func _gather_quest_data() -> Dictionary:
	var dialogue_data := DialogueManager.get_save_data()
	var quests: Dictionary = dialogue_data.get("quests", {})
	
	var sabbatical := _get_sabbatical_node()
	
	return {
		"conversation_history": dialogue_data.get("conversation_history", {}),
		"quests": quests,
		"dog_adopted": _is_dog_adopted(),
		"sabbatical_triggered": sabbatical.sabbatical_active if sabbatical else false,
		"sabbatical_complete": sabbatical.sabbatical_completed_flag if sabbatical else false,
		"woman_kidnapped": BanditInvasion.is_woman_kidnapped(),
		"woman_dead": BanditInvasion._woman_dead,
	}


func _gather_relationship_data() -> Dictionary:
	return RelationshipTracker.get_save_data()


func _gather_sabbatical_data() -> Dictionary:
	var sabbatical := _get_sabbatical_node()
	if not sabbatical:
		return {
			"rare_items_found": [],
			"npc_milestones": [],
			"piano_interaction": false,
			"sabbatical_active": false,
			"sabbatical_completed": false,
			"pois_cleared": 0,
			"pois_cleared_at_start": 0,
			"monster_dog_unlocked": false,
		}
	
	# Determine which rare items the player has found
	var stats := GameManager.player_stats
	var rare_items: Array = []
	if stats:
		for item in sabbatical.required_items:
			if stats.has_item(item):
				rare_items.append(item)
	
	return {
		"rare_items_found": rare_items,
		"npc_milestones": sabbatical.npc_interactions_completed.duplicate(),
		"piano_interaction": sabbatical.hidden_trigger_activated,
		"sabbatical_active": sabbatical.sabbatical_active,
		"sabbatical_completed": sabbatical.sabbatical_completed_flag,
		"pois_cleared": sabbatical.pois_cleared,
		"pois_cleared_at_start": sabbatical.pois_cleared_at_start,
		"monster_dog_unlocked": sabbatical.monster_dog_unlocked,
	}


func _gather_dog_data() -> Dictionary:
	var dog := _get_dog_node()
	if not dog:
		return {
			"adopted": false,
			"phase": "none",
			"pois_cleared_since_adopt": 0,
		}
	
	var phase_str := "none"
	match dog.current_phase:
		DogCompanion.DogPhase.PUPPY:
			phase_str = "puppy"
		DogCompanion.DogPhase.ADULT:
			phase_str = "adult"
		DogCompanion.DogPhase.MONSTER:
			phase_str = "monster"
	
	return {
		"adopted": dog.is_adopted,
		"phase": phase_str,
		"pois_cleared_since_adopt": dog.pois_cleared_count,
	}


func _gather_stats_tracking() -> Dictionary:
	# Stats tracking — pull from GameManager if available, otherwise defaults
	var stats := GameManager.player_stats
	var tracking := {
		"enemies_killed": 0,
		"bosses_defeated": 0,
		"deaths": 0,
		"playtime_seconds": 0.0,
		"pois_cleared_total": 0,
	}
	
	# If GameManager has stats_tracking dict, use it
	if GameManager.has_meta("stats_tracking"):
		var existing: Dictionary = GameManager.get_meta("stats_tracking")
		tracking.merge(existing, true)
	
	return tracking


# ---------------------------------------------------------------------------
# v2 Gather Helpers
# ---------------------------------------------------------------------------

func _gather_active_region_id() -> String:
	# Pull from OverworldRegionManager if available, fallback to GameManager mirror
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and "current_region_id" in region_mgr:
		return region_mgr.current_region_id
	return GameManager.current_region_id


func _gather_active_leg_id() -> String:
	# Pull from LegManager if available, fallback to GameManager mirror
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and "current_leg_id" in leg_mgr:
		return leg_mgr.current_leg_id
	return GameManager.current_leg_id


func _gather_region_state() -> Dictionary:
	return GameManager.region_state.duplicate(true)


func _gather_leg_state() -> Dictionary:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and "leg_states" in leg_mgr:
		return leg_mgr.leg_states.duplicate(true)
	return {}


func _gather_npc_state() -> Dictionary:
	if GameManager.has_meta("npc_state"):
		return GameManager.get_meta("npc_state").duplicate(true)
	return {}


func _gather_recruited_allies() -> Array:
	return GameManager.recruited_allies.duplicate()


func _gather_vehicle_state() -> Dictionary:
	return {
		"active_vehicles": [],
		"destroyed_cars": [],
		"respawn_timers": {},
	}


func _gather_dead_npcs() -> Array:
	var rescue_mgr = get_node_or_null("/root/RescueEventManager")
	if rescue_mgr and "dead_npcs" in rescue_mgr:
		return rescue_mgr.dead_npcs.duplicate()
	return []


# ---------------------------------------------------------------------------
# Load
# ---------------------------------------------------------------------------

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return
	
	var json := JSON.new()
	var err := json.parse(file.get_as_text())
	file.close()
	if err != OK:
		push_warning("SaveManager: Failed to parse save file.")
		return
	
	var data: Dictionary = json.data
	
	# Version migration
	data = _migrate_save(data)
	
	# Apply all state
	_apply_player_data(data.get("player", {}))
	_apply_overworld_data(data.get("overworld", {}))
	_apply_quest_data(data.get("quests", {}))
	_apply_relationship_data(data.get("relationships", {}))
	_apply_sabbatical_data(data.get("sabbatical", {}))
	_apply_dog_data(data.get("dog", {}))
	_apply_stats_tracking(data.get("stats_tracking", {}))
	# v2 multi-region state
	_apply_active_region_id(data.get("active_region_id", "city_center"))
	_apply_active_leg_id(data.get("active_leg_id", ""))
	_apply_region_state(data.get("region_state", {}))
	_apply_leg_state(data.get("leg_state", {}))
	_apply_npc_state(data.get("npc_state", {}))
	_apply_recruited_allies(data.get("recruited_allies", []))
	_apply_vehicle_state(data.get("vehicle_state", {}))
	_apply_dead_npcs(data.get("dead_npcs", []))
	destroyer_broken = data.get("destroyer_broken", false)
	_apply_win_state(data.get("win_state", {}))
	
	if has_node("/root/AchievementManager") and data.has("achievements"):
		get_node("/root/AchievementManager").load_save_data(data.get("achievements", {}))



func _apply_player_data(player_data: Dictionary) -> void:
	var stats := GameManager.player_stats
	if not stats:
		return
	# If a live session snapshot exists it has already been applied and reflects
	# more recent state than the disk save. Don't clobber it.
	if GameManager.has_meta(GameManager.PLAYER_STATE_META):
		return
	
	stats.level = player_data.get("level", GameConfig.INITIAL_LEVEL)
	stats.xp = player_data.get("xp", 0)
	stats.xp_to_next_level = player_data.get("xp_to_next_level", GameConfig.INITIAL_XP_TO_NEXT_LEVEL)
	stats.life = player_data.get("life", GameConfig.INITIAL_MAX_LIFE)
	stats.max_life = player_data.get("max_life", GameConfig.INITIAL_MAX_LIFE)
	stats.ammo = player_data.get("ammo", GameConfig.INITIAL_MAX_AMMO)
	stats.max_ammo = player_data.get("max_ammo", GameConfig.INITIAL_MAX_AMMO)
	stats.cash = player_data.get("cash", 0)
	stats.has_flour_bag = player_data.get("has_flour_bag", false)
	if "equipped_weapon" in player_data:
		stats.equipped_weapon = player_data["equipped_weapon"]
	
	# Inventory — handle both Array and typed array
	var inv = player_data.get("inventory", [])
	stats.inventory.clear()
	for item in inv:
		stats.inventory.append(str(item))
	
	# Abilities — restore from save file
	var ab_list = player_data.get("abilities", [])
	stats.abilities.clear()
	for ab in ab_list:
		stats.abilities.append(str(ab))
	
	# Machine gun state
	var sabbatical := _get_sabbatical_node()
	if sabbatical:
		sabbatical.machine_gun_unlocked = player_data.get("has_machine_gun", false)
		sabbatical.machine_gun_ammo = player_data.get("machine_gun_ammo", 0)


func _apply_overworld_data(overworld_data: Dictionary) -> void:
	# Restore random city entrance screen
	if overworld_data.has("wasteland_entrance_screen"):
		var ent_data = overworld_data["wasteland_entrance_screen"]
		GameManager.set_meta("wasteland_entrance_screen", Vector2i(int(ent_data.get("col", 0)), int(ent_data.get("row", 2))))

	# Restore collected overworld items
	var collected = overworld_data.get("collected_overworld_items", [])
	GameManager.collected_overworld_items.clear()
	for item_id in collected:
		GameManager.collected_overworld_items.append(str(item_id))

	# Restore collected defensive items
	var def_collected = overworld_data.get("collected_defensive_items", [])
	GameManager.collected_defensive_items.clear()
	for item_id in def_collected:
		GameManager.collected_defensive_items.append(str(item_id))

	# Restore threat levels to BanditInvasion
	var threat_levels: Dictionary = overworld_data.get("poi_threat_levels", {})
	for key in threat_levels.keys():
		BanditInvasion._threat_levels[key] = float(threat_levels[key])
	
	# Cleared POIs — set their threat to 0
	var cleared: Array = overworld_data.get("cleared_pois", [])
	for poi_key in cleared:
		if BanditInvasion._threat_levels.has(poi_key):
			BanditInvasion._threat_levels[poi_key] = 0.0
			BanditInvasion._boss_present[poi_key] = false
	
	# Player position and grid cell are applied when the overworld scene loads
	# Store them as metadata on GameManager for the overworld to pick up
	var pos_data: Dictionary = overworld_data.get("player_position", {"x": 0.0, "y": 0.0})
	GameManager.set_meta("saved_overworld_position", Vector2(
		float(pos_data.get("x", 0.0)),
		float(pos_data.get("y", 0.0))
	))
	var cell_data: Dictionary = overworld_data.get("player_grid_cell", {"col": 0, "row": 0})
	GameManager.set_meta("saved_overworld_cell", Vector2i(
		int(cell_data.get("col", 0)),
		int(cell_data.get("row", 0))
	))


func _apply_quest_data(quest_data: Dictionary) -> void:
	# Rebuild DialogueManager state
	var dialogue_save := {
		"conversation_history": quest_data.get("conversation_history", {}),
		"quests": quest_data.get("quests", {}),
	}
	DialogueManager.load_save_data(dialogue_save)
	
	# Restore BanditInvasion woman state
	BanditInvasion._woman_kidnapped = quest_data.get("woman_kidnapped", false)
	BanditInvasion._woman_dead = quest_data.get("woman_dead", false)
	
	# Sabbatical flags are handled in _apply_sabbatical_data


func _apply_relationship_data(rel_data: Dictionary) -> void:
	RelationshipTracker.load_save_data(rel_data)


func _apply_sabbatical_data(sab_data: Dictionary) -> void:
	var sabbatical := _get_sabbatical_node()
	if not sabbatical:
		return
	
	# Restore NPC milestones
	var milestones: Array = sab_data.get("npc_milestones", [])
	sabbatical.npc_interactions_completed.clear()
	for m in milestones:
		sabbatical.npc_interactions_completed.append(str(m))
	
	# Piano interaction
	sabbatical.hidden_trigger_activated = sab_data.get("piano_interaction", false)
	
	# Sabbatical progress state
	sabbatical.sabbatical_active = sab_data.get("sabbatical_active", false)
	sabbatical.sabbatical_completed_flag = sab_data.get("sabbatical_completed", false)
	sabbatical.pois_cleared = sab_data.get("pois_cleared", 0)
	sabbatical.pois_cleared_at_start = sab_data.get("pois_cleared_at_start", 0)
	sabbatical.monster_dog_unlocked = sab_data.get("monster_dog_unlocked", false)


func _apply_dog_data(dog_data: Dictionary) -> void:
	var dog := _get_dog_node()
	if not dog:
		return
	
	dog.is_adopted = dog_data.get("adopted", false)
	dog.pois_cleared_count = dog_data.get("pois_cleared_since_adopt", 0)
	
	var phase_str: String = dog_data.get("phase", "none")
	match phase_str:
		"puppy":
			dog.current_phase = DogCompanion.DogPhase.PUPPY
		"adult":
			dog.current_phase = DogCompanion.DogPhase.ADULT
		"monster":
			dog.current_phase = DogCompanion.DogPhase.MONSTER
		_:
			dog.current_phase = DogCompanion.DogPhase.PUPPY
	
	# Notify sabbatical about dog adoption state
	if dog.is_adopted:
		var sabbatical := _get_sabbatical_node()
		if sabbatical:
			sabbatical.set_dog_companion(true)


func _apply_stats_tracking(tracking_data: Dictionary) -> void:
	var tracking := {
		"enemies_killed": tracking_data.get("enemies_killed", 0),
		"bosses_defeated": tracking_data.get("bosses_defeated", 0),
		"deaths": tracking_data.get("deaths", 0),
		"playtime_seconds": tracking_data.get("playtime_seconds", 0.0),
		"pois_cleared_total": tracking_data.get("pois_cleared_total", 0),
	}
	GameManager.set_meta("stats_tracking", tracking)


# ---------------------------------------------------------------------------
# v2 Apply Helpers
# ---------------------------------------------------------------------------

func _apply_active_region_id(region_id: String) -> void:
	GameManager.current_region_id = region_id
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and "current_region_id" in region_mgr:
		region_mgr.current_region_id = region_id


func _apply_active_leg_id(leg_id: String) -> void:
	GameManager.current_leg_id = leg_id
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and "current_leg_id" in leg_mgr:
		leg_mgr.current_leg_id = leg_id


func _apply_region_state(state: Dictionary) -> void:
	GameManager.region_state = state.duplicate(true)


func _apply_leg_state(state: Dictionary) -> void:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and "leg_states" in leg_mgr:
		leg_mgr.leg_states = state.duplicate(true)


func _apply_npc_state(state: Dictionary) -> void:
	GameManager.set_meta("npc_state", state.duplicate(true))


func _apply_recruited_allies(allies: Array) -> void:
	GameManager.recruited_allies.clear()
	for ally_id in allies:
		GameManager.recruited_allies.append(str(ally_id))


func _apply_vehicle_state(state: Dictionary) -> void:
	GameManager.set_meta("vehicle_state", state)


func _apply_dead_npcs(dead_npcs_data: Array) -> void:
	var rescue_mgr = get_node_or_null("/root/RescueEventManager")
	if rescue_mgr and "dead_npcs" in rescue_mgr:
		rescue_mgr.dead_npcs.clear()
		for npc_id in dead_npcs_data:
			rescue_mgr.dead_npcs.append(str(npc_id))


func _gather_win_state() -> Dictionary:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "win_state" in game_mgr:
		return game_mgr.win_state.duplicate()
	return {
		"kill_path_achieved": false,
		"befriend_path_achieved": false
	}


func _apply_win_state(win_data: Dictionary) -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "win_state" in game_mgr:
		game_mgr.win_state = win_data.duplicate()


# ---------------------------------------------------------------------------
# Version Migration
# ---------------------------------------------------------------------------

func _migrate_save(data: Dictionary) -> Dictionary:
	var version := int(data.get("version", 0))
	
	if version < 1:
		# Add v1 fields with defaults
		if not data.has("player"):
			data["player"] = {}
		if not data.has("overworld"):
			data["overworld"] = {
				"player_position": {"x": 0.0, "y": 0.0},
				"player_grid_cell": {"col": 0, "row": 0},
				"cleared_pois": [],
				"poi_threat_levels": {},
			}
		if not data.has("quests"):
			data["quests"] = {
				"conversation_history": {},
				"quests": {},
				"dog_adopted": false,
				"sabbatical_triggered": false,
				"sabbatical_complete": false,
				"woman_kidnapped": false,
				"woman_dead": false,
			}
		if not data.has("relationships"):
			data["relationships"] = {}
		if not data.has("sabbatical"):
			data["sabbatical"] = {
				"rare_items_found": [],
				"npc_milestones": [],
				"piano_interaction": false,
			}
		if not data.has("dog"):
			data["dog"] = {
				"adopted": false,
				"phase": "none",
				"pois_cleared_since_adopt": 0,
			}
		if not data.has("stats_tracking"):
			data["stats_tracking"] = {
				"enemies_killed": 0,
				"bosses_defeated": 0,
				"deaths": 0,
				"playtime_seconds": 0.0,
				"pois_cleared_total": 0,
			}
		
		# Migrate old flat player data into nested "player" dict
		var player_dict: Dictionary = data["player"]
		for key in ["level", "xp", "xp_to_next_level", "life", "max_life",
					"ammo", "max_ammo", "cash", "inventory", "has_flour_bag"]:
			if data.has(key) and not player_dict.has(key):
				player_dict[key] = data[key]
				data.erase(key)
		
		data["version"] = 1
	
	if version < 2:
		# Migrate v1 saves to v2 — add multi-region fields with safe defaults.
		# Existing v1 fields (player, overworld, quests, relationships, sabbatical,
		# dog, stats_tracking) remain untouched for byte-compatibility.
		if not data.has("save_version"):
			data["save_version"] = 2
		if not data.has("active_region_id"):
			data["active_region_id"] = "city_center"
		if not data.has("active_leg_id"):
			data["active_leg_id"] = ""
		if not data.has("region_state"):
			data["region_state"] = {
				"city_center": {
					"last_screen_x": 0,
					"last_screen_y": 0,
					"threat_color": "white",
				}
			}
		if not data.has("leg_state"):
			data["leg_state"] = {}
		if not data.has("npc_state"):
			data["npc_state"] = {}
		if not data.has("recruited_allies"):
			data["recruited_allies"] = []
		if not data.has("vehicle_state"):
			data["vehicle_state"] = { "active_vehicles": [], "destroyed_cars": [], "respawn_timers": {} }
		data["version"] = 2
	
	if version < 3:
		if not data.has("win_state"):
			data["win_state"] = {
				"kill_path_achieved": false,
				"befriend_path_achieved": false
			}
		data["version"] = 3
	
	return data


# ---------------------------------------------------------------------------
# Delete
# ---------------------------------------------------------------------------

func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _get_sabbatical_node() -> CharlieSabbatical:
	var tree := get_tree()
	if not tree:
		return null
	var node := tree.get_first_node_in_group("sabbatical")
	if node is CharlieSabbatical:
		return node as CharlieSabbatical
	return null


func _get_dog_node() -> DogCompanion:
	var tree := get_tree()
	if not tree:
		return null
	var nodes := tree.get_nodes_in_group("dog_companion")
	for n in nodes:
		if n is DogCompanion:
			return n as DogCompanion
	return null


func _is_dog_adopted() -> bool:
	var dog := _get_dog_node()
	if dog:
		return dog.is_adopted
	return false


## Returns true if the player is currently overlapping a Marker2D with is_save_point metadata.
func _player_at_save_point() -> bool:
	var tree := get_tree()
	if not tree:
		return false

	# Find the player node
	var players := tree.get_nodes_in_group("player")
	if players.is_empty():
		return false
	var player: Node2D = players[0] as Node2D
	if player == null:
		return false

	# Search for Marker2D nodes with is_save_point metadata in the current scene
	var current_scene := tree.current_scene
	if current_scene == null:
		return false

	var save_points := _find_save_point_markers(current_scene)
	for marker in save_points:
		# Check if the player is within range of the save point marker
		var distance := player.global_position.distance_to(marker.global_position)
		if distance <= 48.0:  # Within interaction range
			return true

	return false


## Recursively finds all Marker2D nodes with is_save_point metadata.
func _find_save_point_markers(node: Node) -> Array[Marker2D]:
	var result: Array[Marker2D] = []
	if node is Marker2D and node.has_meta("is_save_point") and node.get_meta("is_save_point") == true:
		result.append(node as Marker2D)
	for child in node.get_children():
		result.append_array(_find_save_point_markers(child))
	return result
