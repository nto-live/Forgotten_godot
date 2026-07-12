extends Node
## RescueEventManager — Autoload managing active rescue events, death timers,
## and NPC permadeath persistence across the overworld.
##
## Listens to BanditInvasion.rescue_event_triggered to create new events.
## Tracks which NPCs have been permanently killed and provides query APIs
## for the placement system and screen generators.

# --- Signals ---
signal npc_died(npc_id: String, roles: Array)
signal npc_rescued(npc_id: String)

# --- Constants ---
const DEATH_TIMER_DURATION := 60.0  # Seconds before NPC dies if not rescued

# --- State ---

## Permanently killed NPC IDs — persisted across save/load.
var dead_npcs: Array[String] = []

## Active rescue events keyed by "col_row" string.
## Value: { "npc_id": String, "timer_remaining": float, "is_paused": bool }
var active_events: Dictionary = {}


# --- Lifecycle ---

func _ready() -> void:
	BanditInvasion.rescue_event_triggered.connect(_on_rescue_event_triggered)


func _process(delta: float) -> void:
	if active_events.is_empty():
		return

	var expired_keys: Array[String] = []

	for key in active_events.keys():
		var event: Dictionary = active_events[key]
		if event.get("is_paused", false):
			continue

		event["timer_remaining"] -= delta

		if event["timer_remaining"] <= 0.0:
			expired_keys.append(key)

	# Process expired events outside the iteration loop
	for key in expired_keys:
		var event: Dictionary = active_events[key]
		_kill_npc(event["npc_id"])
		active_events.erase(key)


# --- Public API ---

## Returns true if the given NPC has been permanently killed.
func is_npc_dead(npc_id: String) -> bool:
	return npc_id in dead_npcs


## Returns the active event data for the given screen, or an empty Dictionary if none.
func get_active_event(col: int, row: int) -> Dictionary:
	var key := _make_key(col, row)
	return active_events.get(key, {})


## Pauses the death timer for the event on the given screen (player left screen).
func pause_event(col: int, row: int) -> void:
	var key := _make_key(col, row)
	if active_events.has(key):
		active_events[key]["is_paused"] = true


## Resumes the death timer for the event on the given screen (player entered screen).
func resume_event(col: int, row: int) -> void:
	var key := _make_key(col, row)
	if active_events.has(key):
		active_events[key]["is_paused"] = false


## Clears the rescue event on the given screen (player engaged and rescued NPC).
func clear_rescue_event(col: int, row: int) -> void:
	var key := _make_key(col, row)
	if active_events.has(key):
		var event: Dictionary = active_events[key]
		var npc_id: String = event.get("npc_id", "")
		active_events.erase(key)
		if not npc_id.is_empty():
			npc_rescued.emit(npc_id)
			# Register with ParkRestorationManager so NPC appears in park
			ParkRestorationManager.rescue_npc(npc_id)


## Registers a cat as rescued and notifies the park restoration system.
func rescue_cat(cat_id: String) -> void:
	if cat_id.is_empty():
		return
	ParkRestorationManager.rescue_cat(cat_id)


## Stores rescue metadata in GameManager and triggers scene transition to the
## bandit encounter scene for the rescue event on the given screen.
func start_rescue_encounter(col: int, row: int) -> void:
	var key := _make_key(col, row)
	if not active_events.has(key):
		push_warning("RescueEventManager: No active event at (%d, %d)." % [col, row])
		return

	var event: Dictionary = active_events[key]
	var npc_id: String = event.get("npc_id", "")

	# Determine bandit count from threat tier (1-5)
	var threat_tier := BanditInvasion.get_threat_tier(col, row)
	var bandit_count := clampi(threat_tier, 1, 5)

	# Determine NPC health based on difficulty of the screen
	var npc_health := _get_npc_health_for_threat(threat_tier)

	# Store rescue metadata in GameManager for the encounter scene to read
	GameManager.set_meta("rescue_target_npc_id", npc_id)
	GameManager.set_meta("rescue_npc_health", npc_health)
	GameManager.set_meta("rescue_bandit_count", bandit_count)
	GameManager.set_meta("rescue_screen_col", col)
	GameManager.set_meta("rescue_screen_row", row)

	# Transition to the bandit encounter scene
	GameManager.change_scene(GameConfig.SCENE_BANDIT_ENCOUNTER)


# --- Internal ---

func _on_rescue_event_triggered(col: int, row: int, npc_id: String) -> void:
	var key := _make_key(col, row)

	# Enforce max-1-per-screen constraint
	if active_events.has(key):
		return

	# If the signal came without a specific NPC, pick a random living one on the screen
	var target_npc_id := npc_id
	if target_npc_id.is_empty():
		target_npc_id = _pick_living_npc_on_screen(col, row)

	if target_npc_id.is_empty():
		return  # No living NPCs on this screen

	# Don't create events for already-dead NPCs
	if is_npc_dead(target_npc_id):
		return

	active_events[key] = {
		"npc_id": target_npc_id,
		"timer_remaining": DEATH_TIMER_DURATION,
		"is_paused": true,  # Starts paused until player enters the screen
	}


func _kill_npc(npc_id: String) -> void:
	if npc_id.is_empty():
		return
	if npc_id in dead_npcs:
		return  # Already dead

	dead_npcs.append(npc_id)

	# Look up the NPC's roles from PlacementRegistry for consequence handling
	var roles: Array = _get_npc_roles(npc_id)
	npc_died.emit(npc_id, roles)

	# Apply gameplay consequences based on the NPC's roles
	_apply_role_consequences(npc_id, roles)


func _get_npc_roles(npc_id: String) -> Array:
	var placement: Dictionary = PlacementRegistry.get_placement(npc_id)
	return placement.get("roles", [])


## Iterates the NPC's roles and applies the appropriate gameplay consequence for each.
func _apply_role_consequences(npc_id: String, roles: Array) -> void:
	for role in roles:
		match role:
			"Shopkeeper":
				_apply_shopkeeper_consequence(npc_id)
			"QuestGiver":
				_apply_quest_giver_consequence(npc_id)
			"Informant":
				_apply_informant_consequence(npc_id)
			"Ally":
				_apply_ally_consequence(npc_id)
			"Ambient":
				pass  # No additional consequence beyond removal


## Shopkeeper: permanently disable the shop associated with this NPC.
func _apply_shopkeeper_consequence(npc_id: String) -> void:
	GameManager.set_meta("shop_disabled_" + npc_id, true)


## QuestGiver: mark all quests associated with this NPC as failed.
func _apply_quest_giver_consequence(npc_id: String) -> void:
	DialogueManager.fail_quests_for_npc(npc_id)


## Informant: mark this NPC's intel entries as permanently unavailable.
func _apply_informant_consequence(npc_id: String) -> void:
	GameManager.set_meta("intel_unavailable_" + npc_id, true)


## Ally: remove this NPC from the available combat support roster.
func _apply_ally_consequence(npc_id: String) -> void:
	GameManager.recruited_allies.erase(npc_id)


func _pick_living_npc_on_screen(col: int, row: int) -> String:
	var placements := PlacementRegistry.get_placements_for_screen("city_center", col, row)
	var living: Array[String] = []

	for entry in placements:
		var id: String = entry.get("npc_id", "")
		if not id.is_empty() and not is_npc_dead(id):
			living.append(id)

	if living.is_empty():
		return ""

	return living[randi() % living.size()]


func _get_npc_health_for_threat(threat_tier: int) -> int:
	# Health scales with difficulty: easy=3, medium=4, hard=5, very_hard=6
	match threat_tier:
		0, 1:
			return 3  # easy
		2:
			return 4  # medium
		3:
			return 5  # hard
		_:
			return 6  # very_hard


func _make_key(col: int, row: int) -> String:
	return "%d_%d" % [col, row]
