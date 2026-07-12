extends Node
## Manages the RPG inventory system with items stored by category.

signal inventory_changed(item_id: String, added: bool)

## Items stored by category. Each category maps item_id -> quantity.
var _items: Dictionary = {
	"collectibles": {},
	"upgrades": {},
	"quest_items": {},
}


func add_item(item_id: String) -> void:
	var item_data = _get_item_data(item_id)
	var category := _get_category(item_data)

	if _items[category].has(item_id):
		var max_stack = item_data.max_stack if item_data else 1
		_items[category][item_id] = mini(_items[category][item_id] + 1, max_stack)
	else:
		_items[category][item_id] = 1

	inventory_changed.emit(item_id, true)


func remove_item(item_id: String) -> void:
	for category in _items.keys():
		if _items[category].has(item_id):
			_items[category][item_id] -= 1
			if _items[category][item_id] <= 0:
				_items[category].erase(item_id)
			inventory_changed.emit(item_id, false)
			return


func has_item(item_id: String) -> bool:
	for category in _items.keys():
		if _items[category].has(item_id):
			return true
	return false


func get_items_by_type(type: String) -> Array:
	if _items.has(type):
		return _items[type].keys()
	return []


func get_all_item_ids() -> Array:
	var result: Array = []
	for category in _items.keys():
		result.append_array(_items[category].keys())
	return result


func clear() -> void:
	for category in _items.keys():
		_items[category].clear()


func get_save_data() -> Dictionary:
	return _items.duplicate(true)


func load_save_data(data: Dictionary) -> void:
	_items = {
		"collectibles": {},
		"upgrades": {},
		"quest_items": {},
	}
	for category in data.keys():
		if _items.has(category):
			for item_id in data[category].keys():
				_items[category][item_id] = int(data[category][item_id])


# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------

func _get_item_data(item_id: String):
	var item_db = get_node_or_null("/root/ItemDatabase")
	if item_db and item_db.has_method("get_item"):
		return item_db.get_item(item_id)
	return null


func _get_category(item_data) -> String:
	if item_data == null:
		return "collectibles"
	match item_data.type:
		"collectible":
			return "collectibles"
		"upgrade":
			return "upgrades"
		"quest_item":
			return "quest_items"
		_:
			return "collectibles"
