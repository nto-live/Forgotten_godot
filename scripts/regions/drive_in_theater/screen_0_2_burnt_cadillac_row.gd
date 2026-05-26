# scripts/regions/drive_in_theater/screen_0_2_burnt_cadillac_row.gd
# Burnt Cadillac Row — Spotlight hazard while reel_king_alive.
# After Reel King defeat, one burnt Cadillac is replaced with a DrivableCadillac.
extends Node2D

@onready var spotlight_beam: Area2D = $SpotlightBeam
@onready var cadillac_swap_marker: Marker2D = $CadillacSwapMarker

var _drivable_cadillac_scene: PackedScene = preload("res://scenes/vehicles/drivable_cadillac.tscn")
var _cadillac_spawned: bool = false


func _ready() -> void:
	_check_reel_king_state()
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_signal("region_state_changed"):
		game_mgr.region_state_changed.connect(_on_region_state_changed)


func _check_reel_king_state() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr:
		var reel_king_alive: bool = game_mgr.get_flag("reel_king_alive", true)
		if not reel_king_alive:
			_disable_spotlight()
			_spawn_drivable_cadillac()


func _on_region_state_changed() -> void:
	_check_reel_king_state()


func _disable_spotlight() -> void:
	if spotlight_beam:
		spotlight_beam.monitoring = false
		spotlight_beam.visible = false


func _spawn_drivable_cadillac() -> void:
	if _cadillac_spawned:
		return
	_cadillac_spawned = true
	if cadillac_swap_marker and _drivable_cadillac_scene:
		var cadillac = _drivable_cadillac_scene.instantiate()
		cadillac.position = cadillac_swap_marker.position
		add_child(cadillac)
