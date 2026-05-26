# scripts/regions/drive_in_theater/screen_1_1_concession_stand.gd
# Concession Stand — Cathedral-style POI entrance (multi-floor).
# The Manager boss (in-POI), Pop-Cart Kid AM/PM location.
extends Node2D

const POI_SCENE := "res://scenes/levels/drive_in_theater/concession_stand.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_concession_stand()


func _enter_concession_stand() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "concession_stand")
