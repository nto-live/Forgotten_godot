# scripts/regions/broken_ski_slope/screen_1_1_slope_mid.gd
# Slope Mid — Open traversal screen with scattered enemies.
# Two-Pole Pete trainer NPC is located here.
extends Node2D

@export var enemy_spawn_count: int = 3
@export var enemy_types: Array[String] = ["snow_bandit", "ice_wolf"]

var enemies_spawned: bool = false


func _ready() -> void:
	_spawn_enemies()


func _spawn_enemies() -> void:
	if enemies_spawned:
		return
	enemies_spawned = true
	# Enemy spawning handled by overworld_screen_generator via PlacementRegistry
