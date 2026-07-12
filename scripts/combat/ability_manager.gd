extends Node
## Autoload singleton that manages singing abilities: unlocking, upgrading, equipping.
## Core abilities (Up Thrust, Down Thrust, Back Dash) are always available.
## Additional abilities can be unlocked and equipped into 4 slots.

signal ability_unlocked(id: String)
signal ability_upgraded(id: String, level: int)

const MAX_EQUIP_SLOTS := 4
const CORE_ABILITY_IDS := ["up_thrust", "down_thrust", "back_dash"]

## All loaded ability definitions keyed by id.
var ability_definitions: Dictionary = {}

## Unlocked ability IDs (core abilities are always unlocked).
var unlocked_abilities: Array[String] = []

## Upgrade level per ability id (starts at 1 when unlocked).
var upgrade_levels: Dictionary = {}

## Equipped ability slots (indices 0-3). Empty string means empty slot.
var equipped_slots: Array[String] = ["", "", "", ""]

## Cooldown timers per ability id (seconds remaining).
var cooldown_timers: Dictionary = {}


func _ready() -> void:
	_load_ability_definitions()
	# Core abilities are always unlocked
	for core_id in CORE_ABILITY_IDS:
		if core_id not in unlocked_abilities:
			unlocked_abilities.append(core_id)
			upgrade_levels[core_id] = 1


func _process(delta: float) -> void:
	# Tick down cooldown timers
	var keys_to_remove: Array[String] = []
	for id in cooldown_timers:
		cooldown_timers[id] -= delta
		if cooldown_timers[id] <= 0.0:
			keys_to_remove.append(id)
	for id in keys_to_remove:
		cooldown_timers.erase(id)


func _load_ability_definitions() -> void:
	## Load all .tres files from data/abilities/ directory.
	var dir := DirAccess.open("res://data/abilities/")
	if not dir:
		push_warning("[AbilityManager] Could not open data/abilities/ directory")
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres"):
			var path := "res://data/abilities/" + file_name
			var res := load(path)
			if res and res.get("id") != null:
				ability_definitions[res.id] = res
		file_name = dir.get_next()
	dir.list_dir_end()


func get_ability(id: String):
	if id in ability_definitions:
		return ability_definitions[id]
	return null


func is_unlocked(id: String) -> bool:
	return id in unlocked_abilities


func unlock_ability(id: String) -> bool:
	## Unlock an ability. Returns true if successful.
	if is_unlocked(id):
		return false
	var ability = get_ability(id)
	if not ability:
		return false
	# Check if player can afford it (Red Orbs via player stats)
	var player_stats = GameManager.player_stats
	if player_stats and "cash" in player_stats:
		if player_stats.cash < ability.unlock_cost:
			return false
		player_stats.add_cash(-ability.unlock_cost)
	unlocked_abilities.append(id)
	upgrade_levels[id] = 1
	ability_unlocked.emit(id)
	return true


func upgrade_ability(id: String) -> bool:
	## Upgrade an ability to the next level. Returns true if successful.
	if not is_unlocked(id):
		return false
	var ability = get_ability(id)
	if not ability:
		return false
	var current_level: int = upgrade_levels.get(id, 1)
	var cost_index := current_level - 1  # Level 1 -> index 0 for next upgrade cost
	if cost_index >= ability.upgrade_costs.size():
		return false  # Max level reached
	var cost: int = ability.upgrade_costs[cost_index]
	var player_stats = GameManager.player_stats
	if player_stats and "cash" in player_stats:
		if player_stats.cash < cost:
			return false
		player_stats.add_cash(-cost)
	upgrade_levels[id] = current_level + 1
	ability_upgraded.emit(id, current_level + 1)
	return true


func get_upgrade_level(id: String) -> int:
	return upgrade_levels.get(id, 0)


func get_effective_damage(id: String) -> float:
	## Get the damage of an ability including upgrade bonuses.
	var ability = get_ability(id)
	if not ability:
		return 0.0
	var level: int = get_upgrade_level(id)
	return ability.damage + ability.damage_per_level * (level - 1)


func equip_ability(id: String, slot: int) -> bool:
	## Equip an unlocked ability into a slot (0-3).
	if slot < 0 or slot >= MAX_EQUIP_SLOTS:
		return false
	if not is_unlocked(id):
		return false
	if id in CORE_ABILITY_IDS:
		return false  # Core abilities don't need equipping
	# Remove from any existing slot
	for i in range(MAX_EQUIP_SLOTS):
		if equipped_slots[i] == id:
			equipped_slots[i] = ""
	equipped_slots[slot] = id
	return true


func unequip_ability(slot: int) -> void:
	if slot >= 0 and slot < MAX_EQUIP_SLOTS:
		equipped_slots[slot] = ""


func use_ability(id: String) -> bool:
	## Attempt to use an ability. Returns true if it fired (not on cooldown).
	if not is_unlocked(id):
		return false
	if is_on_cooldown(id):
		return false
	var ability = get_ability(id)
	if not ability:
		return false
	# Start cooldown
	cooldown_timers[id] = ability.cooldown
	return true


func is_on_cooldown(id: String) -> bool:
	return id in cooldown_timers and cooldown_timers[id] > 0.0


func get_cooldown_remaining(id: String) -> float:
	if id in cooldown_timers:
		return maxf(0.0, cooldown_timers[id])
	return 0.0
