extends Node
## Manages cutscene playback at key story moments.
## Autoload — accessible globally as CutsceneManager.

signal cutscene_started(id: String)
signal cutscene_ended(id: String)

## Path to cutscene data/scene files.
const CUTSCENE_DATA_PATH := "res://data/cutscenes/"
const CUTSCENE_SCENE_PATH := "res://scenes/endings/"

var _playing := false
var _current_id := ""
var _current_scene: Node = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if _playing and event.is_action_pressed("interact"):
		skip_cutscene()
		get_viewport().set_input_as_handled()


## Plays a cutscene by ID. Supports route-variant cutscenes.
## If a route-specific variant exists (e.g., "ending_kill_mobster"), it will be used.
func play_cutscene(id: String) -> void:
	if _playing:
		return

	var scene_path := _resolve_cutscene_path(id)
	if scene_path == "":
		push_warning("CutsceneManager: No cutscene found for id '%s'" % id)
		cutscene_started.emit(id)
		cutscene_ended.emit(id)
		return

	_playing = true
	_current_id = id
	cutscene_started.emit(id)

	var scene_resource := load(scene_path)
	if scene_resource:
		_current_scene = scene_resource.instantiate()
		get_tree().current_scene.add_child(_current_scene)
		# Connect to a "finished" signal if the cutscene scene emits one
		if _current_scene.has_signal("finished"):
			_current_scene.finished.connect(_on_cutscene_finished)
	else:
		push_warning("CutsceneManager: Failed to load cutscene scene at '%s'" % scene_path)
		_end_cutscene()


## Skips the currently playing cutscene.
func skip_cutscene() -> void:
	if not _playing:
		return
	_end_cutscene()


## Returns true if a cutscene is currently playing.
func is_playing() -> bool:
	return _playing


## Resolves the scene path for a cutscene ID, checking for route variants first.
func _resolve_cutscene_path(id: String) -> String:
	# Check for route-variant cutscene first
	var route_system = get_node_or_null("/root/RouteSystem")
	if route_system:
		var route: String = route_system.get_current_route()
		var variant_path := CUTSCENE_SCENE_PATH + id + "_" + route + ".tscn"
		if ResourceLoader.exists(variant_path):
			return variant_path

	# Fall back to base cutscene
	var base_path := CUTSCENE_SCENE_PATH + id + ".tscn"
	if ResourceLoader.exists(base_path):
		return base_path

	# Check data/cutscenes/ as alternative location
	var data_path := CUTSCENE_DATA_PATH + id + ".tscn"
	if ResourceLoader.exists(data_path):
		return data_path

	return ""


func _on_cutscene_finished() -> void:
	_end_cutscene()


func _end_cutscene() -> void:
	if _current_scene and is_instance_valid(_current_scene):
		_current_scene.queue_free()
		_current_scene = null

	var ended_id := _current_id
	_playing = false
	_current_id = ""
	cutscene_ended.emit(ended_id)
