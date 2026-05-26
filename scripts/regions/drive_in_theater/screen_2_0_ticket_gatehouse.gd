# scripts/regions/drive_in_theater/screen_2_0_ticket_gatehouse.gd
# Ticket Gatehouse — Street-style POI entrance.
# Old Smoke one-time encounter (overworld), Bouncer Bryn (in-POI boss).
extends Node2D

const POI_SCENE := "res://scenes/levels/drive_in_theater/ticket_gatehouse.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_ticket_gatehouse()


func _enter_ticket_gatehouse() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "ticket_gatehouse")
