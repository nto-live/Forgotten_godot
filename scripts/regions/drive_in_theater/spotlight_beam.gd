# scripts/regions/drive_in_theater/spotlight_beam.gd
# SpotlightBeam — Area2D on screen (0,2) gated by reel_king_alive flag.
# Spawns audience-member minions when player overlaps while active.
# Disabled permanently after Reel King defeat.
extends Area2D
class_name SpotlightBeam

signal spotlight_disabled

@export var minion_scene: PackedScene
@export var minion_spawn_count: int = 3
@export var spawn_radius: float = 60.0

var _active_spawns: Array = []
var _is_active: bool = true


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_signal("region_state_changed"):
		game_mgr.region_state_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("get_flag"):
		_is_active = game_mgr.get_flag("reel_king_alive", true)
	monitoring = _is_active
	visible = _is_active
	if not _is_active:
		_despawn_all()
		spotlight_disabled.emit()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and _is_active:
		_spawn_audience_minions()


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_despawn_all()


func _spawn_audience_minions() -> void:
	if not minion_scene:
		return
	for i in range(minion_spawn_count):
		var minion = minion_scene.instantiate()
		var angle: float = (TAU / minion_spawn_count) * i
		var offset := Vector2(cos(angle), sin(angle)) * spawn_radius
		minion.position = global_position + offset
		get_parent().add_child(minion)
		_active_spawns.append(minion)


func _despawn_all() -> void:
	for minion in _active_spawns:
		if is_instance_valid(minion):
			minion.queue_free()
	_active_spawns.clear()


func disable_permanently() -> void:
	_is_active = false
	monitoring = false
	visible = false
	_despawn_all()
	spotlight_disabled.emit()
