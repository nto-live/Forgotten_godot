extends Node
## Handles saving and loading full game state.
## See docs/design/save-system.md for the complete schema.

const SAVE_PATH := "user://savegame.json"
const SAVE_VERSION := 5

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
		"rpg": _gather_rpg_data(),
		"park_restoration": _gather_park_restoration_data(),
		"world_progression": _gather_world_progression_data(),
		"quest_manager": _gather_quest_manager_data(),
		"npc_schedules": _gather_npc_schedule_data(),
		"story": _gather_story_data(),
		"stage_progress": _gather_stage_progress_data(),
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
	var state := {
		"active_vehicles": [],
		"destroyed_cars": [],
		"respawn_timers": {},
		"upgrades": _gather_vehicle_upgrades(),
	}
	return state


## Gather vehicle upgrade levels and equipped weapons for all vehicles.
func _gather_vehicle_upgrades() -> Dictionary:
	var upgrades := {}
	var tree := get_tree()
	if not tree:
		return upgrades

	var vehicles := tree.get_nodes_in_group("vehicles")
	# Also check for VehicleBase instances directly
	if vehicles.is_empty():
		var scene := tree.current_scene
		if scene:
			vehicles = _find_vehicles_in_tree(scene)

	for vehicle_node in vehicles:
		if not vehicle_node is VehicleBase:
			continue
		var vb: VehicleBase = vehicle_node as VehicleBase
		var vehicle_id: String = vb.name
		if vb.has_meta("vehicle_id"):
			vehicle_id = str(vb.get_meta("vehicle_id"))

		var weapon_names: Array = []
		for weapon in vb.equipped_weapons:
			if weapon is Node:
				weapon_names.append(weapon.get_class())

		upgrades[vehicle_id] = {
			"speed_level": vb.speed_level,
			"armor_level": vb.armor_level,
			"weapon_level": vb.weapon_level,
			"equipped_weapons": weapon_names,
		}

	# Also store on GameManager meta for persistence across scene changes
	if GameManager.has_meta("vehicle_upgrades"):
		var existing: Dictionary = GameManager.get_meta("vehicle_upgrades")
		for key in existing.keys():
			if not upgrades.has(key):
				upgrades[key] = existing[key]

	return upgrades


## Recursively find VehicleBase nodes in the scene tree.
func _find_vehicles_in_tree(node: Node) -> Array[Node]:
	var results: Array[Node] = []
	if node is VehicleBase:
		results.append(node)
	for child in node.get_children():
		results.append_array(_find_vehicles_in_tree(child))
	return results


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
	_apply_rpg_data(data.get("rpg", {}))
	_apply_park_restoration_data(data.get("park_restoration", {}))
	_apply_world_progression_data(data.get("world_progression", {}))
	_apply_quest_manager_data(data.get("quest_manager", {}))
	_apply_npc_schedule_data(data.get("npc_schedules", {}))
	_apply_story_data(data.get("story", {}))
	_apply_stage_progress_data(data.get("stage_progress", {}))
	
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

	# Store vehicle upgrades on GameManager for vehicles to pick up when they load
	var upgrades: Dictionary = state.get("upgrades", {})
	GameManager.set_meta("vehicle_upgrades", upgrades)

	# Apply upgrades to any currently loaded vehicles
	var tree := get_tree()
	if not tree:
		return

	var vehicles := tree.get_nodes_in_group("vehicles")
	if vehicles.is_empty():
		var scene := tree.current_scene
		if scene:
			vehicles = _find_vehicles_in_tree(scene)

	for vehicle_node in vehicles:
		if not vehicle_node is VehicleBase:
			continue
		var vb: VehicleBase = vehicle_node as VehicleBase
		var vehicle_id: String = vb.name
		if vb.has_meta("vehicle_id"):
			vehicle_id = str(vb.get_meta("vehicle_id"))

		if upgrades.has(vehicle_id):
			var vdata: Dictionary = upgrades[vehicle_id]
			vb.speed_level = int(vdata.get("speed_level", 0))
			vb.armor_level = int(vdata.get("armor_level", 0))
			vb.weapon_level = int(vdata.get("weapon_level", 0))
			vb.current_hp = vb.get_max_hp()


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


func _gather_rpg_data() -> Dictionary:
	var stats := GameManager.player_stats
	var rpg := {
		"red_orbs": stats.red_orbs if stats else 0,
		"luck": stats.luck if stats else 1,
		"walk_speed_level": stats.walk_speed_level if stats else 0,
		"inventory": {},
		"upgrades_purchased": [],
	}

	# Gather RPG inventory from InventoryManager
	var inv_mgr = get_node_or_null("/root/InventoryManager")
	if inv_mgr and inv_mgr.has_method("get_save_data"):
		rpg["inventory"] = inv_mgr.get_save_data()

	# Gather purchased upgrades from UpgradeShopUI (stored on GameManager meta)
	if GameManager.has_meta("upgrades_purchased"):
		var purchased: Array = GameManager.get_meta("upgrades_purchased")
		rpg["upgrades_purchased"] = purchased.duplicate()

	return rpg


func _gather_park_restoration_data() -> Dictionary:
	var park_mgr = get_node_or_null("/root/ParkRestorationManager")
	if park_mgr and park_mgr.has_method("get_save_data"):
		return park_mgr.get_save_data()
	return {
		"rescued_npcs": [],
		"rescued_cats": [],
		"current_stage": 0,
	}


func _gather_world_progression_data() -> Dictionary:
	var data := {
		"unlocked_regions": [],
		"discovered_warps": [],
		"warp_data": {},
		"discovered_secrets": [],
		"connector_history": {},
	}

	# Unlocked regions from OverworldRegionManager
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and "unlocked_regions" in region_mgr:
		data["unlocked_regions"] = region_mgr.unlocked_regions.duplicate()

	# Discovered warps from WarpSystem
	var warp_system = get_node_or_null("/root/WarpSystem")
	if warp_system:
		if "discovered_warps" in warp_system:
			data["discovered_warps"] = warp_system.discovered_warps.duplicate()
		if "_warp_data" in warp_system:
			# Serialize warp data (convert Vector2 positions to dict)
			var warp_data_serialized := {}
			for key in warp_system._warp_data.keys():
				var entry: Dictionary = warp_system._warp_data[key]
				var pos: Vector2 = entry.get("position", Vector2.ZERO)
				warp_data_serialized[key] = {
					"display_name": entry.get("display_name", key),
					"region": entry.get("region", ""),
					"position_x": pos.x,
					"position_y": pos.y,
				}
			data["warp_data"] = warp_data_serialized

	# Discovered secrets — stored on GameManager meta
	if GameManager.has_meta("discovered_secrets"):
		data["discovered_secrets"] = GameManager.get_meta("discovered_secrets").duplicate()

	# Connector level history from ConnectorLevelPool
	var connector_pool = get_node_or_null("/root/ConnectorLevelPool")
	if connector_pool and "played_levels" in connector_pool:
		data["connector_history"] = connector_pool.played_levels.duplicate(true)

	# Serene House gift tracking (Req 6.6, 7.4)
	if GameManager.has_meta("serene_house_gifts_granted"):
		data["serene_house_gifts_granted"] = GameManager.get_meta("serene_house_gifts_granted")
	if GameManager.has_meta("serene_house_first_visit_done"):
		data["serene_house_first_visit_done"] = GameManager.get_meta("serene_house_first_visit_done")

	return data


func _apply_win_state(win_data: Dictionary) -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "win_state" in game_mgr:
		game_mgr.win_state = win_data.duplicate()


func _apply_rpg_data(rpg_data: Dictionary) -> void:
	var stats := GameManager.player_stats
	if stats:
		stats.red_orbs = int(rpg_data.get("red_orbs", 0))
		stats.luck = int(rpg_data.get("luck", 1))
		stats.walk_speed_level = int(rpg_data.get("walk_speed_level", 0))

	# Restore RPG inventory
	var inv_mgr = get_node_or_null("/root/InventoryManager")
	if inv_mgr and inv_mgr.has_method("load_save_data"):
		inv_mgr.load_save_data(rpg_data.get("inventory", {}))

	# Restore purchased upgrades
	var purchased: Array = rpg_data.get("upgrades_purchased", [])
	GameManager.set_meta("upgrades_purchased", purchased.duplicate())


func _apply_park_restoration_data(park_data: Dictionary) -> void:
	var park_mgr = get_node_or_null("/root/ParkRestorationManager")
	if park_mgr and park_mgr.has_method("load_save_data"):
		park_mgr.load_save_data(park_data)


func _apply_world_progression_data(wp_data: Dictionary) -> void:
	# Restore unlocked regions
	var region_mgr = get_node_or_null("/root/OverworldRegionManager")
	if region_mgr and "unlocked_regions" in region_mgr:
		region_mgr.unlocked_regions.clear()
		var regions: Array = wp_data.get("unlocked_regions", ["park"])
		for r in regions:
			if str(r) not in region_mgr.unlocked_regions:
				region_mgr.unlocked_regions.append(str(r))
		# Ensure park is always present
		if "park" not in region_mgr.unlocked_regions:
			region_mgr.unlocked_regions.append("park")

	# Restore discovered warps
	var warp_system = get_node_or_null("/root/WarpSystem")
	if warp_system:
		if "discovered_warps" in warp_system:
			warp_system.discovered_warps.clear()
			var warps: Array = wp_data.get("discovered_warps", [])
			for w in warps:
				warp_system.discovered_warps.append(str(w))

		# Restore warp metadata
		if "_warp_data" in warp_system:
			warp_system._warp_data.clear()
			var warp_data_raw: Dictionary = wp_data.get("warp_data", {})
			for key in warp_data_raw.keys():
				var entry: Dictionary = warp_data_raw[key]
				warp_system._warp_data[key] = {
					"display_name": entry.get("display_name", key),
					"region": entry.get("region", ""),
					"position": Vector2(
						float(entry.get("position_x", 0.0)),
						float(entry.get("position_y", 0.0))
					),
				}

	# Restore discovered secrets
	var secrets: Array = wp_data.get("discovered_secrets", [])
	GameManager.set_meta("discovered_secrets", secrets.duplicate())

	# Restore connector level history
	var connector_pool = get_node_or_null("/root/ConnectorLevelPool")
	if connector_pool and connector_pool.has_method("load_played_levels"):
		connector_pool.load_played_levels(wp_data.get("connector_history", {}))

	# Restore Serene House gift tracking state (Req 6.6, 7.4)
	if wp_data.has("serene_house_gifts_granted"):
		GameManager.set_meta("serene_house_gifts_granted", wp_data["serene_house_gifts_granted"])
	if wp_data.has("serene_house_first_visit_done"):
		GameManager.set_meta("serene_house_first_visit_done", wp_data["serene_house_first_visit_done"])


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
			data["vehicle_state"] = { "active_vehicles": [], "destroyed_cars": [], "respawn_timers": {}, "upgrades": {} }
		elif not data["vehicle_state"].has("upgrades"):
			data["vehicle_state"]["upgrades"] = {}
		data["version"] = 2
	
	if version < 3:
		if not data.has("win_state"):
			data["win_state"] = {
				"kill_path_achieved": false,
				"befriend_path_achieved": false
			}
		if not data.has("park_restoration"):
			data["park_restoration"] = {
				"rescued_npcs": [],
				"rescued_cats": [],
				"current_stage": 0,
			}
		data["version"] = 3

	if version < 4:
		if not data.has("world_progression"):
			data["world_progression"] = {
				"unlocked_regions": ["park"],
				"discovered_warps": [],
				"warp_data": {},
				"discovered_secrets": [],
				"connector_history": {},
			}
		data["version"] = 4

	if version < 5:
		if not data.has("story"):
			data["story"] = {
				"story_manager": {"route_affinity": 0, "flags": {}},
				"npc_storyline_progress": {},
			}
		data["version"] = 5
	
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


# ---------------------------------------------------------------------------
# NPC Systems Save/Load
# ---------------------------------------------------------------------------

## Gathers QuestManager state for saving.
func _gather_quest_manager_data() -> Dictionary:
	var quest_mgr = get_node_or_null("/root/QuestManager")
	if quest_mgr and quest_mgr.has_method("get_save_data"):
		return quest_mgr.get_save_data()
	return {}


## Gathers NPC schedule and position state for saving.
func _gather_npc_schedule_data() -> Dictionary:
	var npc_mgr = get_node_or_null("/root/NPCManager")
	if not npc_mgr:
		return {}

	var data := {}
	var npc_ids: Array = npc_mgr.get_all_npc_ids()
	for npc_id: String in npc_ids:
		var npc: Node2D = npc_mgr.get_npc(npc_id)
		if npc and is_instance_valid(npc):
			var npc_data := {
				"position_x": npc.global_position.x,
				"position_y": npc.global_position.y,
			}
			if npc.has_method("get_job_type"):
				npc_data["job_type"] = npc.get_job_type()
			if "current_activity" in npc:
				npc_data["current_activity"] = npc.current_activity
			data[npc_id] = npc_data

	data["_game_time"] = npc_mgr.game_time
	return data


## Applies QuestManager state from a save.
func _apply_quest_manager_data(qm_data: Dictionary) -> void:
	var quest_mgr = get_node_or_null("/root/QuestManager")
	if quest_mgr and quest_mgr.has_method("load_save_data"):
		quest_mgr.load_save_data(qm_data)


## Applies NPC schedule and position state from a save.
func _apply_npc_schedule_data(schedule_data: Dictionary) -> void:
	if schedule_data.is_empty():
		return

	# Restore game time to NPCManager
	var npc_mgr = get_node_or_null("/root/NPCManager")
	if npc_mgr and schedule_data.has("_game_time"):
		npc_mgr.game_time = float(schedule_data["_game_time"])

	# Store NPC position overrides for when NPCs load into the scene
	var npc_positions := {}
	for key: String in schedule_data:
		if key.begins_with("_"):
			continue
		var npc_data: Dictionary = schedule_data[key]
		npc_positions[key] = {
			"position": Vector2(
				float(npc_data.get("position_x", 0.0)),
				float(npc_data.get("position_y", 0.0))
			),
			"current_activity": npc_data.get("current_activity", "idle"),
		}

	GameManager.set_meta("npc_schedule_state", npc_positions)


# ---------------------------------------------------------------------------
# Story State Save/Load
# ---------------------------------------------------------------------------

## Gathers story state (route affinity, flags, NPC storyline progress) for saving.
func _gather_story_data() -> Dictionary:
	var data := {}

	# StoryManager state
	var story_mgr = get_node_or_null("/root/StoryManager")
	if story_mgr and story_mgr.has_method("get_save_data"):
		data["story_manager"] = story_mgr.get_save_data()
	else:
		data["story_manager"] = {"route_affinity": 0, "flags": {}}

	# NPC storyline progress — current chapter per NPC
	data["npc_storyline_progress"] = _gather_npc_storyline_progress()

	return data


## Gathers NPC storyline progress (current chapter per NPC).
func _gather_npc_storyline_progress() -> Dictionary:
	if GameManager.has_meta("npc_storyline_progress"):
		return GameManager.get_meta("npc_storyline_progress").duplicate(true)
	return {}


## Applies story state from a save.
func _apply_story_data(story_data: Dictionary) -> void:
	if story_data.is_empty():
		return

	# Restore StoryManager state
	var story_mgr = get_node_or_null("/root/StoryManager")
	if story_mgr and story_mgr.has_method("load_save_data"):
		story_mgr.load_save_data(story_data.get("story_manager", {}))

	# Restore NPC storyline progress
	var progress: Dictionary = story_data.get("npc_storyline_progress", {})
	GameManager.set_meta("npc_storyline_progress", progress.duplicate(true))


# ---------------------------------------------------------------------------
# Stage Progress Save/Load
# ---------------------------------------------------------------------------

## Gathers stage progress data for saving.
func _gather_stage_progress_data() -> Dictionary:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if not leg_mgr:
		return {}

	var stages_completed: Array = leg_mgr.stages_completed.duplicate() if "stages_completed" in leg_mgr else []
	var secrets_found: Dictionary = leg_mgr.secrets_found.duplicate(true) if "secrets_found" in leg_mgr else {}
	var bosses_defeated: Array = leg_mgr.bosses_defeated.duplicate() if "bosses_defeated" in leg_mgr else []

	return {
		"stages_completed": stages_completed,
		"secrets_found": secrets_found,
		"bosses_defeated": bosses_defeated,
	}


## Applies stage progress data from a save.
func _apply_stage_progress_data(progress_data: Dictionary) -> void:
	if progress_data.is_empty():
		return

	var leg_mgr = get_node_or_null("/root/LegManager")
	if not leg_mgr:
		return

	# Restore stages completed
	if "stages_completed" in leg_mgr:
		leg_mgr.stages_completed.clear()
		var completed: Array = progress_data.get("stages_completed", [])
		for stage_id in completed:
			leg_mgr.stages_completed.append(str(stage_id))

	# Restore secrets found per stage
	if "secrets_found" in leg_mgr:
		leg_mgr.secrets_found.clear()
		var secrets: Dictionary = progress_data.get("secrets_found", {})
		for stage_id: String in secrets.keys():
			var secret_list: Array = secrets[stage_id]
			var typed_list: Array[String] = []
			for s in secret_list:
				typed_list.append(str(s))
			leg_mgr.secrets_found[stage_id] = typed_list

	# Restore bosses defeated
	if "bosses_defeated" in leg_mgr:
		leg_mgr.bosses_defeated.clear()
		var bosses: Array = progress_data.get("bosses_defeated", [])
		for boss_id in bosses:
			leg_mgr.bosses_defeated.append(str(boss_id))
