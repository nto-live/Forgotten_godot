# scripts/regions/broken_ski_slope/screen_3_2_gondola_graveyard.gd
# Gondola Graveyard — Sewer-style POI entrance.
# The Cracked Gondolier drops the Lift Cable generator part.
extends Node2D

const POI_SCENE := "res://scenes/levels/broken_ski_slope/gondola_graveyard.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_gondola_graveyard()


func _enter_gondola_graveyard() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "gondola_graveyard")
