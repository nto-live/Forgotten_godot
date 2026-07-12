extends Node
## ParkRestorationManager — Autoload singleton tracking rescued NPCs and cats.
## Calculates the park restoration stage based on total rescued count.
## Stage thresholds: 0=0 rescued, 1=3+, 2=8+, 3=15+

# --- Signals ---
signal npc_rescued(id: String)
signal cat_rescued(id: String)
signal stage_changed(new_stage: int)

# --- State ---
var rescued_npcs: Array[String] = []
var rescued_cats: Array[String] = []

# Cached stage to detect transitions
var _current_stage: int = 0


# --- Public API ---

## Registers an NPC as rescued. Emits npc_rescued and checks for stage change.
func rescue_npc(id: String) -> void:
	if id.is_empty():
		return
	if id in rescued_npcs:
		return
	rescued_npcs.append(id)
	npc_rescued.emit(id)
	_check_stage_change()


## Registers a cat as rescued. Emits cat_rescued and checks for stage change.
func rescue_cat(id: String) -> void:
	if id.is_empty():
		return
	if id in rescued_cats:
		return
	rescued_cats.append(id)
	cat_rescued.emit(id)
	_check_stage_change()


## Returns the current restoration stage (0-3).
func get_stage() -> int:
	return _current_stage


## Returns total number of rescued NPCs + cats.
func get_rescued_count() -> int:
	return rescued_npcs.size() + rescued_cats.size()


## Returns true if the given NPC has been rescued.
func is_npc_rescued(id: String) -> bool:
	return id in rescued_npcs


## Returns true if the given cat has been rescued.
func is_cat_rescued(id: String) -> bool:
	return id in rescued_cats


## Returns save data for park restoration state.
func get_save_data() -> Dictionary:
	return {
		"rescued_npcs": rescued_npcs.duplicate(),
		"rescued_cats": rescued_cats.duplicate(),
		"current_stage": _current_stage,
	}


## Restores park restoration state from save data.
func load_save_data(data: Dictionary) -> void:
	rescued_npcs.clear()
	for npc_id in data.get("rescued_npcs", []):
		rescued_npcs.append(str(npc_id))

	rescued_cats.clear()
	for cat_id in data.get("rescued_cats", []):
		rescued_cats.append(str(cat_id))

	_current_stage = _calculate_stage()


# --- Internal ---

func _check_stage_change() -> void:
	var new_stage := _calculate_stage()
	if new_stage != _current_stage:
		_current_stage = new_stage
		stage_changed.emit(_current_stage)


func _calculate_stage() -> int:
	var count := get_rescued_count()
	if count >= 15:
		return 3
	elif count >= 8:
		return 2
	elif count >= 3:
		return 1
	else:
		return 0
