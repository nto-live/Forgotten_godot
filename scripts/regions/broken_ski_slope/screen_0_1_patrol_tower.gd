# scripts/regions/broken_ski_slope/screen_0_1_patrol_tower.gd
# Patrol Tower — Street-style POI entrance. Vertical climb.
# Spotter Mags boss drops sniper rifle.
extends Node2D

const POI_SCENE := "res://scenes/levels/broken_ski_slope/patrol_tower.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_patrol_tower()


func _enter_patrol_tower() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "patrol_tower")
