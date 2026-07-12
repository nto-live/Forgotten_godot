extends Node
## Manages dialogue state, loads dialogue data, evaluates conditions, and applies effects.
## Autoload — accessible globally as DialogueManager.

signal dialogue_started(npc_id: String)
signal dialogue_ended(npc_id: String)
signal choice_made(npc_id: String, choice_index: int)

## Relationship tier thresholds for dialogue selection.
const TIER_HOSTILE_MAX := -30
const TIER_NEUTRAL_MAX := 30
const TIER_FRIENDLY_MAX := 70

## All loaded dialogue data keyed by npc_id.
var _dialogue_data: Dictionary = {}

## Tracks which conversations have been seen/completed per NPC.
## Format: { "npc_id": { "conversation_id": times_seen } }
var _conversation_history: Dictionary = {}

## Active quest tracking. Format: { "quest_id": "active" | "complete" }
var _quests: Dictionary = {}

## Reference to the dialogue UI instance.
var _dialogue_ui: Node = null

## Currently active NPC for the dialogue session.
var _active_npc_id: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_all_dialogue()
	_generate_procedural_dialogue()


func _generate_procedural_dialogue() -> void:
	var first_names := ["Silas", "Cassian", "Maeve", "Gideon", "Beatrix", "Vance", "Kaelen", "Fiona", "Dante", "Helena", "Julian", "Clara", "Orion", "Lyra", "Jasper", "Iris", "Valerian", "Seraphina", "Dorian", "Elowen"]
	var last_names := ["Stone", "Vance", "Blackwood", "Frost", "Ironwood", "Sterling", "Holloway", "Thorne", "Clay", "Miller", "Ashford", "Kingsley", "Lockwood", "Cross", "Vane", "Mercer", "Rook", "Gallow", "Grimm", "Bane"]
	var titles := ["the Cursed", "the Blind", "the Broken", "the Mysterious", "the Lost", "the Mad", "the Wise", "the Silent", "the Exile", "the Ghost", "the Drunkard", "the Scholar", "the Scavenger", "the Smuggler"]
	
	var backstories := [
		"I once ran a successful baking business until a radioactive pie exploded in my face.",
		"I spent twenty years cataloging the species of toxic sewer rats. Fascinating creatures.",
		"I am a retired safe-cracker. Now I just crack walnuts for the local squirrels.",
		"A radioactive leak gave me perfect pitch, but it also made my cassock glow in the dark.",
		"I keep finding weird coins inside old radio transmitters. I think the music is cursed.",
		"They kicked me out of the cathedral for blessing loaded handguns before choir practice.",
		"I grow flowers using graveyard soil. The blooms are illegal, but they smell delicious.",
		"My radio broadcasts get intercepted by alien signals. Or maybe it's just heavy static.",
		"I collect copper wiring from abandoned vending machines. It's a tough but honest living.",
		"I sold my soul to a mysterious merchant for a golden pocket watch that ticks backwards."
	]

	var quest_items := ["VintageWineBottle", "GoldenPocketWatch", "OperaTicketStub", "FamilyPhotograph", "SilverCigarCase", "FlourBag", "Crucifix"]

	var rng := RandomNumberGenerator.new()
	
	for i in range(1, 1001):
		var npc_id := "proc_npc_%d" % i
		rng.seed = hash(npc_id)
		
		var f_name: String = first_names[rng.randi() % first_names.size()]
		var l_name: String = last_names[rng.randi() % last_names.size()]
		var title: String = titles[rng.randi() % titles.size()]
		var display_name := "%s %s %s" % [f_name, l_name, title]
		
		# Role
		var role_roll := rng.randf()
		var role := "Ambient"
		if role_roll < 0.60:
			role = "Ambient"
		elif role_roll < 0.80:
			role = "Shopkeeper"
		elif role_roll < 0.95:
			role = "QuestGiver"
		else:
			role = "Cursed"

		var backstory: String = backstories[rng.randi() % backstories.size()]
		var conversations := {}
		
		match role:
			"Ambient":
				conversations["start"] = {
					"priority": 1,
					"lines": [
						{"text": "Hello, Charlie. My name is %s." % display_name},
						{"text": backstory},
						{"text": "Stay safe out there in the decline."}
					],
					"choices": []
				}
			"Shopkeeper":
				conversations["start"] = {
					"priority": 1,
					"lines": [
						{"text": "Greetings, traveler! I am %s." % display_name},
						{"text": "I sell random goods from the decline. Care to trade?"}
					],
					"choices": [
						{"text": "Show me what you have.", "next": "open_shop"},
						{"text": "No thank you.", "next": null}
					]
				}
				conversations["open_shop"] = {
					"lines": [
						{"text": "Right away. Let's see what strikes your eye..."}
					],
					"effect": "open_proc_shop"
				}
			"QuestGiver":
				var q_item: String = quest_items[rng.randi() % quest_items.size()]
				conversations["start"] = {
					"priority": 1,
					"condition": "not_quest_complete_proc_quest_%d" % i,
					"lines": [
						{"text": "Charlie! I am %s." % display_name},
						{"text": "I desperately need a %s for my research." % q_item}
					],
					"choices": [
						{"text": "I have one right here!", "condition": "has_item_%s" % q_item, "next": "complete_quest"},
						{"text": "I will keep an eye out for it.", "next": null}
					]
				}
				conversations["complete_quest"] = {
					"lines": [
						{"text": "Incredible! Thank you so much! Here is a reward."}
					],
					"effect": "complete_proc_quest_%s_%d" % [q_item, i]
				}
				conversations["quest_done"] = {
					"priority": 2,
					"condition": "quest_complete_proc_quest_%d" % i,
					"lines": [
						{"text": "Thank you again for the %s. You are a savior!" % q_item}
					],
					"choices": []
				}
			"Cursed":
				conversations["start"] = {
					"priority": 1,
					"lines": [
						{"text": "Charlie... I am %s..." % display_name},
						{"text": "The shadows... they whisper of your doom... feel the curse creep through your veins..."}
					],
					"effect": "apply_curse",
					"choices": []
				}
		
		_dialogue_data[npc_id] = {
			"npc_id": npc_id,
			"npc_name": display_name,
			"conversations": conversations
		}
		
	# Destroyer Dialogue
	var dest_id := "proc_npc_destroyer"
	var dest_convs := {}
	dest_convs["start"] = {
		"priority": 1,
		"lines": [
			{"text": "Behold... the absolute end of all things!"}
		],
		"effect": "trigger_screen_kill",
		"choices": []
	}
	_dialogue_data[dest_id] = {
		"npc_id": dest_id,
		"npc_name": "Gorgon the Shattered",
		"conversations": dest_convs
	}


# ---------------------------------------------------------------------------
# Data Loading
# ---------------------------------------------------------------------------

## Loads all dialogue JSON files from res://data/dialogue/ recursively.
func _load_all_dialogue() -> void:
	_load_dialogue_dir("res://data/dialogue/")


## Recursively scans a directory for .json dialogue files.
func _load_dialogue_dir(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if not dir:
		push_warning("DialogueManager: Could not open %s" % dir_path)
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if dir.current_is_dir() and not file_name.begins_with("."):
			_load_dialogue_dir(dir_path + file_name + "/")
		elif file_name.ends_with(".json"):
			_load_dialogue_file(dir_path + file_name)
		file_name = dir.get_next()
	dir.list_dir_end()


## Loads a single dialogue JSON file and stores it by npc_id.
func _load_dialogue_file(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if not file:
		push_warning("DialogueManager: Could not open %s" % path)
		return

	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	if error != OK:
		push_warning("DialogueManager: JSON parse error in %s: %s" % [path, json.get_error_message()])
		return

	var data: Dictionary = json.data
	if data.has("npc_id"):
		_dialogue_data[data["npc_id"]] = data
	else:
		push_warning("DialogueManager: Missing npc_id in %s" % path)


# ---------------------------------------------------------------------------
# Dialogue Flow
# ---------------------------------------------------------------------------

## Starts a dialogue session with the given NPC. Returns true if a conversation was found.
func start_dialogue(npc_id: String) -> bool:
	if not _dialogue_data.has(npc_id):
		push_warning("DialogueManager: No dialogue data for '%s'" % npc_id)
		return false

	var conversation := get_best_conversation(npc_id)
	if conversation.is_empty():
		return false

	_active_npc_id = npc_id
	dialogue_started.emit(npc_id)

	# Pause game entities but keep UI responsive
	get_tree().paused = true

	# Open the dialogue UI
	if _dialogue_ui and _dialogue_ui.has_method("open_dialogue"):
		var npc_data: Dictionary = _dialogue_data[npc_id]
		_dialogue_ui.open_dialogue(npc_id, npc_data.get("npc_id", npc_id), conversation)

	return true


## Called by DialogueUI when the conversation finishes.
func end_dialogue() -> void:
	var npc_id := _active_npc_id
	_active_npc_id = ""

	# Unpause game
	get_tree().paused = false

	dialogue_ended.emit(npc_id)


## Called by DialogueUI when a choice is selected.
func on_choice_selected(choice_index: int, choice_data: Dictionary) -> void:
	# Apply relationship change from choice
	if choice_data.has("relationship"):
		var amount: int = int(choice_data["relationship"])
		RelationshipTracker.change_relationship(_active_npc_id, amount)

	choice_made.emit(_active_npc_id, choice_index)

	# If the choice chains to another conversation, return it
	if choice_data.has("next") and choice_data["next"] != null:
		var next_id: String = choice_data["next"]
		var npc_data: Dictionary = _dialogue_data[_active_npc_id]
		var conversations: Dictionary = npc_data.get("conversations", {})
		if conversations.has(next_id):
			var next_conv: Dictionary = conversations[next_id]
			# Apply effects of the chained conversation
			if next_conv.has("effect"):
				_apply_effect(next_conv["effect"])
			# Record history
			_record_conversation(_active_npc_id, next_id)
			# Show the chained conversation in UI
			if _dialogue_ui and _dialogue_ui.has_method("show_conversation"):
				_dialogue_ui.show_conversation(next_conv)
			return

	# No chain — end dialogue
	end_dialogue()


## Applies effects for the completed conversation.
func apply_conversation_effects(conversation_id: String) -> void:
	if _active_npc_id.is_empty():
		return
	var npc_data: Dictionary = _dialogue_data.get(_active_npc_id, {})
	var conversations: Dictionary = npc_data.get("conversations", {})
	if conversations.has(conversation_id):
		var conv: Dictionary = conversations[conversation_id]
		if conv.has("effect"):
			_apply_effect(conv["effect"])
	_record_conversation(_active_npc_id, conversation_id)


# ---------------------------------------------------------------------------
# Conversation Selection
# ---------------------------------------------------------------------------

## Returns the best available conversation for the NPC based on conditions and priority.
func get_best_conversation(npc_id: String) -> Dictionary:
	var npc_data: Dictionary = _dialogue_data.get(npc_id, {})
	var conversations: Dictionary = npc_data.get("conversations", {})

	var best_conv: Dictionary = {}
	var best_priority: int = -1
	var best_id: String = ""

	for conv_id: String in conversations:
		var conv: Dictionary = conversations[conv_id]

		# Skip conversations that require a choice chain (they're triggered by choices)
		if not conv.has("lines"):
			continue

		# Check condition
		if conv.has("condition"):
			if not _evaluate_condition(conv["condition"]):
				continue

		# Pick highest priority (or first valid if no priority set)
		var priority: int = conv.get("priority", 0)
		if priority > best_priority:
			best_priority = priority
			best_conv = conv
			best_id = conv_id

	# Store which conversation was selected for effect application later
	if not best_id.is_empty():
		best_conv["_id"] = best_id

	return best_conv


# ---------------------------------------------------------------------------
# Conditions
# ---------------------------------------------------------------------------

## Public condition evaluator. Supports compound conditions joined by " AND ".
## Called by LegManager and other systems that need to check unlock conditions.
func evaluate_condition(condition: String) -> bool:
	# Handle compound AND conditions
	if " AND " in condition:
		var parts: PackedStringArray = condition.split(" AND ")
		for part in parts:
			if not _evaluate_condition(part.strip_edges()):
				return false
		return true
	return _evaluate_condition(condition)


## Evaluates a single condition string. Returns true if the condition is met.
func _evaluate_condition(condition: String) -> bool:
	var stats: PlayerStats = GameManager.player_stats
	if not stats:
		return false

	# player_hp_below_50 — HP is less than 50% of max
	if condition == "player_hp_below_50":
		return stats.life < (stats.max_life / 2)

	# player_hp_full — HP equals max
	if condition == "player_hp_full":
		return stats.life == stats.max_life

	# has_item_X — player has item X in inventory
	if condition.begins_with("has_item_"):
		var item_name: String = condition.substr("has_item_".length())
		return stats.has_item(item_name)

	# quest_active_X — quest X is currently active
	if condition.begins_with("quest_active_"):
		var quest_id: String = condition.substr("quest_active_".length())
		return _quests.get(quest_id, "") == "active"

	# quest_complete_X — quest X has been completed
	if condition.begins_with("quest_complete_"):
		var quest_id: String = condition.substr("quest_complete_".length())
		return _quests.get(quest_id, "") == "complete"

	# not_quest_complete_X
	if condition.begins_with("not_quest_complete_"):
		var quest_id: String = condition.substr("not_quest_complete_".length())
		return _quests.get(quest_id, "") != "complete"

	# cake_quest_not_started — special shorthand
	if condition == "cake_quest_not_started":
		return not _quests.has("cake_quest")

	# relationship_X_gte_N — NPC X relationship >= N
	if condition.begins_with("relationship_"):
		var parts: PackedStringArray = condition.substr("relationship_".length()).rsplit("_gte_", true, 1)
		if parts.size() == 2:
			var rel_npc_id: String = parts[0]
			var threshold: int = int(parts[1])
			return RelationshipTracker.get_relationship(rel_npc_id) >= threshold

	# dog_adopted
	if condition == "dog_adopted":
		return stats.has_item("DogCollar") or stats.has_item("dog_adopted")

	# region_cleared_X — true if region X's threat_level is "white"
	if condition.begins_with("region_cleared_"):
		var region_id: String = condition.substr("region_cleared_".length())
		var region_mgr = get_node_or_null("/root/OverworldRegionManager")
		if region_mgr:
			var descriptor = region_mgr.get_descriptor(region_id)
			if descriptor:
				return descriptor.threat_level == "white"
		return false

	# leg_unlocked_X — true if leg X has been unlocked (exists in leg_states)
	if condition.begins_with("leg_unlocked_"):
		var leg_id: String = condition.substr("leg_unlocked_".length())
		var leg_mgr = get_node_or_null("/root/LegManager")
		if leg_mgr:
			return leg_mgr.leg_states.has(leg_id)
		return false

	# encounter_resolved_X — true if one-time encounter X has been resolved
	if condition.begins_with("encounter_resolved_"):
		var encounter_id: String = condition.substr("encounter_resolved_".length())
		var placement_reg = get_node_or_null("/root/PlacementRegistry")
		if placement_reg:
			return placement_reg.is_resolved(encounter_id)
		return false

	# Default: unknown condition fails gracefully
	push_warning("DialogueManager: Unknown condition '%s'" % condition)
	return false


# ---------------------------------------------------------------------------
# Effects
# ---------------------------------------------------------------------------

## Applies a game effect triggered by dialogue completion.
func _apply_effect(effect: String) -> void:
	var stats: PlayerStats = GameManager.player_stats
	if not stats:
		return

	# heal_player — restore HP by WOMAN_HEAL_AMOUNT
	if effect == "heal_player":
		stats.heal(GameConfig.WOMAN_HEAL_AMOUNT)
		AudioManager.play_sfx("heal")
		return

	# give_xp_N — grant N XP
	if effect.begins_with("give_xp_"):
		var amount: int = int(effect.substr("give_xp_".length()))
		stats.add_xp(amount)
		return

	# give_item_X — add item to inventory
	if effect.begins_with("give_item_"):
		var item_name: String = effect.substr("give_item_".length())
		stats.add_item(item_name)
		return

	# start_quest_X — activate a quest
	if effect.begins_with("start_quest_") or effect.begins_with("start_"):
		var quest_id: String = ""
		if effect.begins_with("start_quest_"):
			quest_id = effect.substr("start_quest_".length())
		else:
			quest_id = effect.substr("start_".length())
		_quests[quest_id] = "active"
		return

	# complete_quest_X — mark quest as done
	if effect.begins_with("complete_quest_") or effect.begins_with("complete_"):
		var quest_id: String = ""
		if effect.begins_with("complete_quest_"):
			quest_id = effect.substr("complete_quest_".length())
		else:
			quest_id = effect.substr("complete_".length())
		_quests[quest_id] = "complete"
		# Grant quest XP
		stats.add_xp(GameConfig.CAKE_QUEST_XP)
		# Register sabbatical milestone
		var sabbatical := get_tree().get_first_node_in_group("sabbatical")
		if sabbatical and sabbatical.has_method("register_npc_interaction"):
			sabbatical.register_npc_interaction("Woman_CakeQuest")
		return

	# start_cake_quest — shorthand
	if effect == "start_cake_quest":
		_quests["cake_quest"] = "active"
		return

	# complete_cake_quest — shorthand
	if effect == "complete_cake_quest":
		_quests["cake_quest"] = "complete"
		if stats:
			stats.remove_item("FlourBag")
			stats.add_xp(GameConfig.CAKE_QUEST_XP)
		RelationshipTracker.change_relationship(_active_npc_id, 2)
		var sabbatical := get_tree().get_first_node_in_group("sabbatical")
		if sabbatical and sabbatical.has_method("register_npc_interaction"):
			sabbatical.register_npc_interaction("Woman_CakeQuest")
		return

	# register_sabbatical_X
	if effect.begins_with("register_sabbatical_"):
		var milestone: String = effect.substr("register_sabbatical_".length())
		var sabbatical := get_tree().get_first_node_in_group("sabbatical")
		if sabbatical and sabbatical.has_method("register_npc_interaction"):
			sabbatical.register_npc_interaction(milestone)
		return

	# unlock_leg_X — marks leg X as unlocked in LegManager
	if effect.begins_with("unlock_leg_"):
		var leg_id: String = effect.substr("unlock_leg_".length())
		var leg_mgr = get_node_or_null("/root/LegManager")
		if leg_mgr:
			if not leg_mgr.leg_states.has(leg_id):
				leg_mgr.leg_states[leg_id] = leg_mgr._create_default_leg_state()
			else:
				leg_mgr.leg_states[leg_id]["unlocked"] = true
		return

	# mark_encounter_resolved_X — marks encounter X as resolved in PlacementRegistry
	if effect.begins_with("mark_encounter_resolved_"):
		var encounter_id: String = effect.substr("mark_encounter_resolved_".length())
		var placement_reg = get_node_or_null("/root/PlacementRegistry")
		if placement_reg:
			placement_reg.mark_resolved(encounter_id)
		return

	# set_region_threat_X_white — sets region X's threat_level to "white"
	if effect.begins_with("set_region_threat_") and effect.ends_with("_white"):
		var region_id: String = effect.substr("set_region_threat_".length(), effect.length() - "set_region_threat_".length() - "_white".length())
		var region_mgr = get_node_or_null("/root/OverworldRegionManager")
		if region_mgr:
			var descriptor = region_mgr.get_descriptor(region_id)
			if descriptor:
				descriptor.threat_level = "white"
		return

	# recruit_ally_X — adds ally X to GameManager.recruited_allies
	if effect.begins_with("recruit_ally_"):
		var ally_id: String = effect.substr("recruit_ally_".length())
		if not GameManager.recruited_allies.has(ally_id):
			GameManager.recruited_allies.append(ally_id)
		return

	# open_proc_shop
	if effect == "open_proc_shop":
		var npcs = get_tree().get_nodes_in_group("npcs")
		for npc in npcs:
			if npc.get("npc_id") == _active_npc_id and npc.has_method("open_shop"):
				npc.open_shop()
				break
		return

	# apply_curse
	if effect == "apply_curse":
		var roll := randf()
		if roll < 0.25:
			stats.take_damage(int(stats.max_life * 0.2)) # take 20% max life damage
			AudioManager.play_sfx("hit")
		elif roll < 0.50:
			stats.add_cash(-10) # lose 10 cash
		elif roll < 0.75:
			stats.add_xp(50) # mysterious positive curse
		else:
			# Apply visual modulate to player
			var player_node = get_tree().get_first_node_in_group("player")
			if player_node:
				player_node.modulate = Color(0.6, 0.2, 0.8) # purple curse!
		AudioManager.play_sfx("shoot")
		return

	# trigger_screen_kill
	if effect == "trigger_screen_kill":
		# Trigger the event
		var overworld = get_tree().current_scene
		if overworld and overworld.has_method("trigger_proc_screen_kill"):
			overworld.trigger_proc_screen_kill()
		else:
			# If in side-scroller, kill all enemies via level generator / level controller
			var active_waves = get_tree().get_nodes_in_group("level_controller")
			for controller in active_waves:
				if controller.has_method("trigger_proc_screen_kill"):
					controller.trigger_proc_screen_kill()
				elif controller.has_method("defeat_all_active_enemies"):
					controller.defeat_all_active_enemies()
					
		# Mark destroyer broken in save manager
		SaveManager.set("destroyer_broken", true)
		SaveManager.save_game()
		
		# Break the NPC visual
		var npcs = get_tree().get_nodes_in_group("npcs")
		for npc in npcs:
			if npc.get("npc_id") == "proc_npc_destroyer" and npc.has_method("shatter"):
				npc.shatter()
				break
		return

	# complete_proc_quest_X_Y
	if effect.begins_with("complete_proc_quest_"):
		var parts := effect.substr("complete_proc_quest_".length()).split("_")
		if parts.size() >= 2:
			var q_item := parts[0]
			var idx := int(parts[1])
			if stats.has_item(q_item):
				stats.remove_item(q_item)
				_quests["proc_quest_%d" % idx] = "complete"
				stats.add_xp(100)
				stats.add_cash(50)
				AudioManager.play_sfx("levelup")
		return

	push_warning("DialogueManager: Unknown effect '%s'" % effect)


# ---------------------------------------------------------------------------
# History & State
# ---------------------------------------------------------------------------

## Records that a conversation was seen.
func _record_conversation(npc_id: String, conversation_id: String) -> void:
	if not _conversation_history.has(npc_id):
		_conversation_history[npc_id] = {}
	var npc_history: Dictionary = _conversation_history[npc_id]
	npc_history[conversation_id] = npc_history.get(conversation_id, 0) + 1


## Registers the dialogue UI node so the manager can open it.
func register_ui(ui_node: Node) -> void:
	_dialogue_ui = ui_node


## Returns whether a quest is active.
func is_quest_active(quest_id: String) -> bool:
	return _quests.get(quest_id, "") == "active"


## Returns whether a quest is complete.
func is_quest_complete(quest_id: String) -> bool:
	return _quests.get(quest_id, "") == "complete"


## Marks all quests associated with the given NPC as "failed".
## Scans the NPC's dialogue conversations for start_quest effects and fails those quest IDs.
func fail_quests_for_npc(npc_id: String) -> void:
	var npc_data: Dictionary = _dialogue_data.get(npc_id, {})
	var conversations: Dictionary = npc_data.get("conversations", {})
	for conv_id: String in conversations:
		var conv: Dictionary = conversations[conv_id]
		var effect: String = conv.get("effect", "")
		if effect.begins_with("start_quest_"):
			var quest_id: String = effect.substr("start_quest_".length())
			_quests[quest_id] = "failed"
		elif effect.begins_with("start_"):
			var quest_id: String = effect.substr("start_".length())
			_quests[quest_id] = "failed"


# ---------------------------------------------------------------------------
# Save / Load
# ---------------------------------------------------------------------------

## Returns all dialogue state for saving.
func get_save_data() -> Dictionary:
	return {
		"conversation_history": _conversation_history.duplicate(true),
		"quests": _quests.duplicate(),
	}


## Loads dialogue state from a save.
func load_save_data(data: Dictionary) -> void:
	_conversation_history = data.get("conversation_history", {})
	_quests = data.get("quests", {})


# ---------------------------------------------------------------------------
# Relationship-Tier Dialogue Selection
# ---------------------------------------------------------------------------

## Returns the relationship tier string for dialogue selection.
## hostile (<-30), neutral (-30 to 30), friendly (30 to 70), close (>70)
func get_dialogue_tier(npc_id: String) -> String:
	var value: int = RelationshipTracker.get_relationship(npc_id)
	if value < TIER_HOSTILE_MAX:
		return "hostile"
	elif value <= TIER_NEUTRAL_MAX:
		return "neutral"
	elif value <= TIER_FRIENDLY_MAX:
		return "friendly"
	else:
		return "close"


## Returns the best conversation for an NPC considering relationship tier.
## Looks for tier-specific conversations (e.g., "start_friendly", "start_hostile")
## before falling back to the generic best conversation.
func get_tiered_conversation(npc_id: String) -> Dictionary:
	var npc_data: Dictionary = _dialogue_data.get(npc_id, {})
	var conversations: Dictionary = npc_data.get("conversations", {})
	var tier := get_dialogue_tier(npc_id)

	# Try tier-specific conversation first (e.g., "start_friendly")
	var tier_key := "start_%s" % tier
	if conversations.has(tier_key):
		var conv: Dictionary = conversations[tier_key]
		if conv.has("lines"):
			if not conv.has("condition") or _evaluate_condition(conv["condition"]):
				return conv

	# Fall back to standard best conversation
	return get_best_conversation(npc_id)


## Returns quest-state dialogue for an NPC based on active/completed quests.
## Checks for conversations keyed like "quest_active_<quest_id>" or "quest_complete_<quest_id>".
func get_quest_dialogue(npc_id: String, quest_id: String) -> Dictionary:
	var npc_data: Dictionary = _dialogue_data.get(npc_id, {})
	var conversations: Dictionary = npc_data.get("conversations", {})

	# Check if quest is complete — show completion dialogue
	if _quests.get(quest_id, "") == "complete":
		var complete_key := "quest_complete_%s" % quest_id
		if conversations.has(complete_key):
			return conversations[complete_key]

	# Check if quest is active — show progress dialogue
	if _quests.get(quest_id, "") == "active":
		var active_key := "quest_active_%s" % quest_id
		if conversations.has(active_key):
			return conversations[active_key]

	return {}


## Returns route-specific dialogue options for the current player route.
## Looks for conversations keyed like "route_mobster" or "route_musician".
func get_route_dialogue(npc_id: String) -> Dictionary:
	var npc_data: Dictionary = _dialogue_data.get(npc_id, {})
	var conversations: Dictionary = npc_data.get("conversations", {})

	var current_route: String = ""
	if GameManager.has_meta("chosen_route"):
		current_route = GameManager.get_meta("chosen_route")

	if current_route.is_empty():
		return {}

	var route_key := "route_%s" % current_route
	if conversations.has(route_key):
		var conv: Dictionary = conversations[route_key]
		if not conv.has("condition") or _evaluate_condition(conv["condition"]):
			return conv

	return {}
