class_name HintNPC
extends "res://scripts/npc/npc_base.gd"
## NPC that provides gameplay hints, either for free or for a cost.

## Whether this NPC charges for hints.
@export var is_paid: bool = false

## Cost in red orbs for paid hints.
@export var hint_cost: int = 10

## Path to hints data file (JSON).
@export var hints_file: String = ""

## Loaded hints array. Each entry: { "hint": String, "context": String, "region": String }
var _hints: Array = []

## Index of the last hint shown (cycles through available hints).
var _hint_index: int = 0


func _ready() -> void:
	super._ready()
	_load_hints()


## Loads hints from the data file.
func _load_hints() -> void:
	if hints_file.is_empty():
		return

	var file := FileAccess.open(hints_file, FileAccess.READ)
	if not file:
		push_warning("HintNPC: Could not open hints file '%s'" % hints_file)
		return

	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	if error != OK:
		push_warning("HintNPC: JSON parse error in '%s'" % hints_file)
		return

	if json.data is Array:
		_hints = json.data
	elif json.data is Dictionary and json.data.has("hints"):
		_hints = json.data["hints"]


## Override fallback interaction to show hints.
func _fallback_interaction() -> void:
	if _hints.is_empty():
		_show_message("I have nothing to tell you right now.")
		return

	if is_paid:
		_try_paid_hint()
	else:
		_show_free_hint()


## Shows a free hint to the player.
func _show_free_hint() -> void:
	var hint := _get_contextual_hint()
	_show_message("%s: \"%s\"" % [npc_name, hint])


## Attempts to show a paid hint, deducting currency if affordable.
func _try_paid_hint() -> void:
	var stats: PlayerStats = GameManager.player_stats
	if not stats:
		_show_message("%s: \"Come back when you have something to trade.\"" % npc_name)
		return

	if stats.red_orbs < hint_cost:
		_show_message("%s: \"That'll cost %d red orbs. You don't have enough.\"" % [npc_name, hint_cost])
		return

	# Deduct cost and show hint
	stats.spend_red_orbs(hint_cost)
	var hint := _get_contextual_hint()
	_show_message("%s: \"%s\"" % [npc_name, hint])


## Returns a contextual hint based on player progress and location.
func _get_contextual_hint() -> String:
	if _hints.is_empty():
		return "I have no wisdom to share."

	# Try to find a hint matching the current region
	var current_region: String = GameManager.current_region_id
	var contextual_hints: Array = []

	for hint_entry in _hints:
		if hint_entry is Dictionary:
			var region: String = hint_entry.get("region", "")
			if region.is_empty() or region == current_region:
				contextual_hints.append(hint_entry.get("hint", ""))
		elif hint_entry is String:
			contextual_hints.append(hint_entry)

	if contextual_hints.is_empty():
		# Fall back to all hints
		for hint_entry in _hints:
			if hint_entry is Dictionary:
				contextual_hints.append(hint_entry.get("hint", ""))
			elif hint_entry is String:
				contextual_hints.append(hint_entry)

	if contextual_hints.is_empty():
		return "I have no wisdom to share."

	# Cycle through hints
	_hint_index = _hint_index % contextual_hints.size()
	var hint: String = contextual_hints[_hint_index]
	_hint_index += 1
	return hint


## Shows a message via DialogueUI.
func _show_message(message: String) -> void:
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message(message)
