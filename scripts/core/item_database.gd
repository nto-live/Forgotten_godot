extends Node
## Loads and provides access to all item definitions from data/items/.

var _items: Dictionary = {}  # id -> ItemData


func _ready() -> void:
	_load_items()


func get_item(id: String):
	return _items.get(id, null)


func get_items_by_type(type: String) -> Array:
	var result: Array = []
	for item in _items.values():
		if item.type == type:
			result.append(item)
	return result


func _load_items() -> void:
	var dir_path := "res://data/items/"
	var dir := DirAccess.open(dir_path)
	if dir == null:
		push_warning("ItemDatabase: Could not open data/items/ directory.")
		return

	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.ends_with(".tres"):
			var item = load(dir_path + file_name)
			if item and item.get("id") != null and item.id != "":
				_items[item.id] = item
		file_name = dir.get_next()
	dir.list_dir_end()
