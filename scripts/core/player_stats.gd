class_name PlayerStats
extends Node
## Tracks player progression: level, HP, ammo, XP, cash, inventory.

signal stats_changed
signal player_died
signal level_up(new_level: int)

var level: int = GameConfig.INITIAL_LEVEL
var xp: int = 0
var xp_to_next_level: int = GameConfig.INITIAL_XP_TO_NEXT_LEVEL
var life: int = GameConfig.INITIAL_MAX_LIFE
var max_life: int = GameConfig.INITIAL_MAX_LIFE
var ammo: int = GameConfig.INITIAL_MAX_AMMO
var max_ammo: int = GameConfig.INITIAL_MAX_AMMO
var cash: int = 0
var ticket_stubs: int = 0
var inventory: Array[String] = []
var has_flour_bag: bool = false


func take_damage(damage: int) -> void:
	life = maxi(0, life - damage)
	stats_changed.emit()
	AudioManager.play_sfx("hit")
	if life <= 0:
		player_died.emit()


func heal(amount: int) -> void:
	life = mini(life + amount, max_life)
	stats_changed.emit()


func add_xp(xp_amount: int) -> void:
	xp += xp_amount
	while xp >= xp_to_next_level:
		xp -= xp_to_next_level
		_level_up()
	stats_changed.emit()


func _level_up() -> void:
	level += 1
	max_life += 1
	max_ammo += 1
	life = max_life
	ammo = max_ammo
	xp_to_next_level = roundi(xp_to_next_level * GameConfig.XP_LEVEL_SCALING)
	AudioManager.play_sfx("levelup")
	level_up.emit(level)


func add_cash(amount: int) -> void:
	cash += amount
	stats_changed.emit()


func get_ticket_stubs() -> int:
	return ticket_stubs


func add_ticket_stubs(amount: int) -> void:
	ticket_stubs += amount
	stats_changed.emit()


func spend_ticket_stubs(amount: int) -> bool:
	if ticket_stubs >= amount:
		ticket_stubs -= amount
		stats_changed.emit()
		return true
	return false


func use_ammo(amount: int) -> void:
	ammo = maxi(0, ammo - amount)
	stats_changed.emit()


func restore_ammo(amount: int) -> void:
	ammo = mini(ammo + amount, max_ammo)
	stats_changed.emit()


func has_ammo() -> bool:
	return ammo > 0


func add_item(item_name: String) -> bool:
	## Adds an item to inventory. Returns true if accepted, false if rejected.
	## Already-owned items are accepted (no-op) so dupes don't waste pickups.
	## Quest items always accept; regular items respect INVENTORY_MAX_SLOTS.
	if item_name in inventory:
		return true
	if item_name not in GameConfig.QUEST_ITEMS and inventory.size() >= GameConfig.INVENTORY_MAX_SLOTS:
		return false
	inventory.append(item_name)
	stats_changed.emit()
	return true


func has_inventory_space(item_name: String) -> bool:
	## True if add_item would accept this item right now.
	if item_name in inventory:
		return true
	if item_name in GameConfig.QUEST_ITEMS:
		return true
	return inventory.size() < GameConfig.INVENTORY_MAX_SLOTS


func remove_item(item_name: String) -> bool:
	var idx := inventory.find(item_name)
	if idx >= 0:
		inventory.remove_at(idx)
		stats_changed.emit()
		return true
	return false


func has_item(item_name: String) -> bool:
	return item_name in inventory


func reset_stats() -> void:
	level = GameConfig.INITIAL_LEVEL
	xp = 0
	xp_to_next_level = GameConfig.INITIAL_XP_TO_NEXT_LEVEL
	max_life = GameConfig.INITIAL_MAX_LIFE
	life = max_life
	max_ammo = GameConfig.INITIAL_MAX_AMMO
	ammo = max_ammo
	cash = 0
	ticket_stubs = 0
	inventory.clear()
	has_flour_bag = false
	stats_changed.emit()
