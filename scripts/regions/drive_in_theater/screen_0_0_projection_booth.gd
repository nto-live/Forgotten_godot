# scripts/regions/drive_in_theater/screen_0_0_projection_booth.gd
# Projection Booth — Cathedral-style POI entrance (vertical).
# Splice the Errand Boy (overworld), The Projectionist (in-POI sub-boss).
extends Node2D

const POI_SCENE := "res://scenes/levels/drive_in_theater/projection_booth.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_projection_booth()


func _enter_projection_booth() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "projection_booth")
