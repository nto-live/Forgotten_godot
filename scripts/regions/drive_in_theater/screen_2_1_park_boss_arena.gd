# scripts/regions/drive_in_theater/screen_2_1_park_boss_arena.gd
# Park Boss Arena — Region boss screen for The Reel King.
extends Node2D

const BOSS_SCENE := "res://scenes/levels/drive_in_theater/park_boss_arena.tscn"

@onready var boss_entrance: Area2D = $BossEntrance


func _ready() -> void:
	if boss_entrance:
		boss_entrance.body_entered.connect(_on_boss_entered)


func _on_boss_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_enter_boss_arena()


func _enter_boss_arena() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("enter_poi"):
		game_mgr.enter_poi(BOSS_SCENE, "park_boss_arena")
