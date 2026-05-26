# scripts/regions/drive_in_theater/screen_2_2_restroom_block.gd
# Restroom Block — Sewer-style POI entrance, gated by Drive-In master key.
# Mop-and-Bucket Maggs (in-POI shop), The Pipe Bandit (in-POI boss).
extends Node2D

const POI_SCENE := "res://scenes/levels/drive_in_theater/restroom_block.tscn"

@onready var poi_entrance: Area2D = $POIEntrance


func _ready() -> void:
	if poi_entrance:
		poi_entrance.body_entered.connect(_on_poi_entered)


func _on_poi_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_attempt_enter_restroom()


func _attempt_enter_restroom() -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("has_item"):
		if player_stats.has_item(GameConfig.ITEM_DRIVE_IN_MASTER_KEY):
			_enter_restroom_block()
		else:
			_show_locked_message()
	else:
		_show_locked_message()


func _enter_restroom_block() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(POI_SCENE, "restroom_block")


func _show_locked_message() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("start_dialogue"):
		dialogue_mgr.start_dialogue("restroom_block_locked")
