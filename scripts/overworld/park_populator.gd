class_name ParkPopulator
extends Node2D
## Spawns rescued NPCs and cats into the Park scene based on ParkRestorationManager state.
## Also manages the dog companion instance in park mode.

@export var npc_scene: PackedScene = null
@export var cat_scene: PackedScene = null
@export var dog_companion_scene: PackedScene = null

## Container node for spawned NPCs
@export var npc_container: Node2D = null
## Container node for spawned cats
@export var cat_container: Node2D = null
## Park bounds for cat/dog wander area
@export var park_bounds: Rect2 = Rect2(0, 0, 320, 240)

var _dog_instance: DogCompanion = null


func _ready() -> void:
	_populate_npcs()
	_populate_cats()
	_spawn_dog_companion()

	# Listen for new rescues while in the park
	ParkRestorationManager.npc_rescued.connect(_on_npc_rescued)
	ParkRestorationManager.cat_rescued.connect(_on_cat_rescued)


## Spawns all rescued NPCs at their designated ParkNPCSlot positions.
func _populate_npcs() -> void:
	var slots := _get_npc_slots()
	for slot in slots:
		if ParkRestorationManager.is_npc_rescued(slot.npc_id):
			_spawn_npc_at_slot(slot)


## Spawns all rescued cats with idle behaviors.
func _populate_cats() -> void:
	for cat_id in ParkRestorationManager.rescued_cats:
		_spawn_cat(cat_id)


## Spawns the dog companion in park wander mode.
func _spawn_dog_companion() -> void:
	if dog_companion_scene:
		_dog_instance = dog_companion_scene.instantiate() as DogCompanion
		if _dog_instance:
			_dog_instance.set_meta("park_mode", true)
			_dog_instance.set_meta("park_bounds", park_bounds)
			add_child(_dog_instance)
			_dog_instance.position = Vector2(park_bounds.position.x + park_bounds.size.x * 0.5, park_bounds.position.y + park_bounds.size.y * 0.5)
	else:
		# Try to find existing dog companion in scene
		var dogs := get_tree().get_nodes_in_group("dog_companion")
		if dogs.size() > 0:
			_dog_instance = dogs[0] as DogCompanion
			if _dog_instance:
				_dog_instance.set_meta("park_mode", true)
				_dog_instance.set_meta("park_bounds", park_bounds)


## Finds all ParkNPCSlot nodes in the scene tree.
func _get_npc_slots() -> Array[ParkNPCSlot]:
	var slots: Array[ParkNPCSlot] = []
	var slot_nodes := get_tree().get_nodes_in_group("park_npc_slot")
	for node in slot_nodes:
		if node is ParkNPCSlot:
			slots.append(node as ParkNPCSlot)
	return slots


## Spawns an NPC at the given slot position.
func _spawn_npc_at_slot(slot: ParkNPCSlot) -> void:
	if not npc_scene:
		return
	var container := npc_container if npc_container else self
	var npc_instance := npc_scene.instantiate() as Node2D
	if npc_instance:
		npc_instance.position = slot.global_position
		if npc_instance.has_method("set_npc_id"):
			npc_instance.set_npc_id(slot.npc_id)
		if not slot.patrol_area.has_no_area() and npc_instance.has_method("set_patrol_area"):
			npc_instance.set_patrol_area(slot.patrol_area)
		container.add_child(npc_instance)


## Spawns a cat with idle behavior at a random position within park bounds.
func _spawn_cat(cat_id: String) -> void:
	if not cat_scene:
		return
	var container := cat_container if cat_container else self
	var cat_instance := cat_scene.instantiate() as Node2D
	if cat_instance:
		# Random position within park bounds
		var x := randf_range(park_bounds.position.x, park_bounds.end.x)
		var y := randf_range(park_bounds.position.y, park_bounds.end.y)
		cat_instance.position = Vector2(x, y)
		if cat_instance.has_method("set_cat_id"):
			cat_instance.set_cat_id(cat_id)
		if cat_instance.has_method("set_wander_bounds"):
			cat_instance.set_wander_bounds(park_bounds)
		container.add_child(cat_instance)


## Called when a new NPC is rescued while in the park.
func _on_npc_rescued(id: String) -> void:
	var slots := _get_npc_slots()
	for slot in slots:
		if slot.npc_id == id:
			_spawn_npc_at_slot(slot)
			return


## Called when a new cat is rescued while in the park.
func _on_cat_rescued(id: String) -> void:
	_spawn_cat(id)
