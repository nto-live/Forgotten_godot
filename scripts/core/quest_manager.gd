extends Node
## Manages quest lifecycle: acceptance, progress tracking, and completion.
## Autoload — accessible globally as QuestManager.

signal quest_accepted(id: String)
signal quest_completed(id: String)
signal quest_failed(id: String)
signal quest_objective_updated(quest_id: String, obj_id: String)
signal quest_available(id: String)

## Quest states
enum QuestState { AVAILABLE, ACTIVE, COMPLETED, FAILED }

## All loaded quest definitions keyed by quest ID.
var _quest_definitions: Dictionary = {}

## Current quest states: quest_id -> QuestState
var _quest_states: Dictionary = {}

## Active quest progress: quest_id -> { obj_id: current_count }
var _quest_progress: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_quest_definitions()


# ---------------------------------------------------------------------------
# Data Loading
# ---------------------------------------------------------------------------

## Loads all quest resource files from res://data/quests/
func _load_quest_definitions() -> void:
	var dir := DirAccess.open("res://data/quests/")
	if not dir:
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres") or file_name.ends_with(".res"):
			var path := "res://data/quests/" + file_name
			var quest_res = load(path)
			if quest_res and quest_res.get("id") != null:
				_quest_definitions[quest_res.id] = quest_res
		file_name = dir.get_next()
	dir.list_dir_end()


## Registers a quest definition at runtime (for dynamically created quests).
func register_quest(quest) -> void:
	if quest and not quest.id.is_empty():
		_quest_definitions[quest.id] = quest


# ---------------------------------------------------------------------------
# Quest State Management
# ---------------------------------------------------------------------------

## Returns true if a quest is available to accept (prerequisites met, relationship met).
func is_quest_available(id: String) -> bool:
	if not _quest_definitions.has(id):
		return false

	# Already active or completed
	var state = _quest_states.get(id, -1)
	if state == QuestState.ACTIVE or state == QuestState.COMPLETED:
		return false

	var quest = _quest_definitions[id]

	# Check prerequisite quests
	for prereq_id: String in quest.prerequisite_quests:
		if _quest_states.get(prereq_id, -1) != QuestState.COMPLETED:
			return false

	# Check relationship requirement
	if quest.required_relationship > 0 and not quest.giver_npc_id.is_empty():
		var rel_value := RelationshipTracker.get_relationship(quest.giver_npc_id)
		if rel_value < quest.required_relationship:
			return false

	# Check route requirement
	if not quest.required_route.is_empty():
		var current_route: String = ""
		if GameManager.has_meta("chosen_route"):
			current_route = GameManager.get_meta("chosen_route")
		if current_route != quest.required_route:
			return false

	return true


## Accepts a quest, moving it to ACTIVE state.
func accept_quest(id: String) -> void:
	if not _quest_definitions.has(id):
		push_warning("QuestManager: Unknown quest '%s'" % id)
		return

	if not is_quest_available(id):
		push_warning("QuestManager: Quest '%s' is not available" % id)
		return

	_quest_states[id] = QuestState.ACTIVE

	# Initialize progress tracking
	var quest = _quest_definitions[id]
	var progress: Dictionary = {}
	for obj in quest.objectives:
		progress[obj.id] = 0
	_quest_progress[id] = progress

	quest_accepted.emit(id)


## Updates an objective's progress. Automatically completes quest if all objectives met.
func update_objective(quest_id: String, obj_id: String, amount: int = 1) -> void:
	if _quest_states.get(quest_id, -1) != QuestState.ACTIVE:
		return

	if not _quest_progress.has(quest_id):
		return

	var progress: Dictionary = _quest_progress[quest_id]
	if not progress.has(obj_id):
		return

	progress[obj_id] = progress[obj_id] + amount
	quest_objective_updated.emit(quest_id, obj_id)

	# Check if all objectives are complete
	if _all_objectives_complete(quest_id):
		complete_quest(quest_id)


## Completes a quest and grants rewards.
func complete_quest(id: String) -> void:
	if _quest_states.get(id, -1) != QuestState.ACTIVE:
		return

	_quest_states[id] = QuestState.COMPLETED

	# Grant rewards
	var quest = _quest_definitions[id]
	if quest.rewards:
		_grant_rewards(quest)

	quest_completed.emit(id)


## Fails a quest.
func fail_quest(id: String) -> void:
	if _quest_states.get(id, -1) != QuestState.ACTIVE:
		return

	_quest_states[id] = QuestState.FAILED
	quest_failed.emit(id)


## Returns all currently active quests.
func get_active_quests() -> Array:
	var active: Array = []
	for quest_id: String in _quest_states:
		if _quest_states[quest_id] == QuestState.ACTIVE:
			if _quest_definitions.has(quest_id):
				active.append(_quest_definitions[quest_id])
	return active


## Returns the state of a quest.
func get_quest_state(id: String) -> int:
	return _quest_states.get(id, -1)


## Returns true if a quest has been completed.
func is_quest_completed(id: String) -> bool:
	return _quest_states.get(id, -1) == QuestState.COMPLETED


## Returns the current progress for a quest objective.
func get_objective_progress(quest_id: String, obj_id: String) -> int:
	if _quest_progress.has(quest_id):
		return _quest_progress[quest_id].get(obj_id, 0)
	return 0


# ---------------------------------------------------------------------------
# Internal Helpers
# ---------------------------------------------------------------------------

## Checks if all objectives for a quest are complete.
func _all_objectives_complete(quest_id: String) -> bool:
	if not _quest_definitions.has(quest_id):
		return false

	var quest = _quest_definitions[quest_id]
	var progress: Dictionary = _quest_progress.get(quest_id, {})

	for obj in quest.objectives:
		var current: int = progress.get(obj.id, 0)
		if current < obj.target_count:
			return false
	return true


## Called by RelationshipTracker when a tier changes. Re-evaluates quest availability.
func _check_quest_unlocks(npc_id: String) -> void:
	for quest_id: String in _quest_definitions:
		var quest = _quest_definitions[quest_id]
		if quest.giver_npc_id == npc_id and is_quest_available(quest_id):
			quest_available.emit(quest_id)


## Grants quest rewards to the player.
func _grant_rewards(quest) -> void:
	var stats: PlayerStats = GameManager.player_stats
	if not stats:
		return

	var rewards = quest.rewards

	# Red orbs
	if rewards.red_orbs > 0:
		stats.red_orbs += rewards.red_orbs

	# Items
	for item_id: String in rewards.items:
		stats.add_item(item_id)

	# Relationship gain with quest giver
	if rewards.relationship_gain > 0 and not quest.giver_npc_id.is_empty():
		RelationshipTracker.change_relationship(quest.giver_npc_id, rewards.relationship_gain)

	# Set flags
	for flag: String in rewards.flags_set:
		GameManager.set_meta(flag, true)


# ---------------------------------------------------------------------------
# Save / Load
# ---------------------------------------------------------------------------

## Returns all quest state for saving.
func get_save_data() -> Dictionary:
	return {
		"quest_states": _quest_states.duplicate(),
		"quest_progress": _quest_progress.duplicate(true),
	}


## Loads quest state from a save.
func load_save_data(data: Dictionary) -> void:
	_quest_states = data.get("quest_states", {})
	_quest_progress = data.get("quest_progress", {})
