# scripts/regions/broken_ski_slope/screen_1_0_crevasse.gd
# Crevasse — Sewer-style POI entrance for two-step Lila rescue.
# Contains Frost Crawler mid-boss and Lila trapped in ice.
extends Node2D

const POI_SCENE := "res://scenes/levels/broken_ski_slope/crevasse.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_crevasse_poi()


func _enter_crevasse_poi() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "crevasse")
