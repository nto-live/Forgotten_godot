# scripts/regions/drive_in_theater/drivable_cadillac_swap.gd
# Drivable Cadillac Swap — Handles the replacement of a burnt Cadillac
# with a DrivableCadillac scene instance on screen (0,2) after Reel King defeat.
extends Node2D

@export var drivable_cadillac_scene: PackedScene
@export var burnt_cadillac_node_path: NodePath

var _cadillac_spawned: bool = false


func _ready() -> void:
	_check_reel_king_state()
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_signal("region_state_changed"):
		game_mgr.region_state_changed.connect(_on_region_state_changed)


func _on_region_state_changed() -> void:
	_check_reel_king_state()


func _check_reel_king_state() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("get_flag"):
		var reel_king_alive: bool = game_mgr.get_flag("reel_king_alive", true)
		if not reel_king_alive and not _cadillac_spawned:
			_swap_cadillac()


func _swap_cadillac() -> void:
	_cadillac_spawned = true
	# Remove burnt cadillac
	if burnt_cadillac_node_path:
		var burnt = get_node_or_null(burnt_cadillac_node_path)
		if burnt:
			var spawn_pos: Vector2 = burnt.position
			burnt.queue_free()
			# Spawn drivable cadillac
			if drivable_cadillac_scene:
				var cadillac = drivable_cadillac_scene.instantiate()
				cadillac.position = spawn_pos
				get_parent().add_child(cadillac)
