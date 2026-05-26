# scripts/encounters/bandit_roadblock.gd
# Bandit roadblock encounter for the Mountain Road leg.
# Spawns bandit enemies that block passage until defeated.
# Uses existing combat system. Persists cleared state via LegManager.
class_name BanditRoadblock
extends Node2D

signal roadblock_cleared
signal roadblock_failed

## Unique identifier for this roadblock instance (used for persistence).
@export var roadblock_id := "mountain_road_bandit_roadblock"
## Number of bandits to spawn.
@export var bandit_count := 3
## Threat level for enemy composition.
@export var threat_level := 2

@onready var trigger_area: Area2D = $TriggerArea
@onready var barrier: StaticBody2D = $Barrier
@onready var spawn_points: Node2D = $SpawnPoints

var _enemies_alive := 0
var _is_active := false
var _is_cleared := false


func _ready() -> void:
	# Check if this roadblock was already cleared
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.current_leg_id != "":
		var state: Dictionary = leg_mgr.leg_states.get(leg_mgr.current_leg_id, {})
		var broken: Array = state.get("roadblocks_broken", [])
		if broken.has(roadblock_id):
			_is_cleared = true
			_remove_barrier()
			return

	if trigger_area:
		trigger_area.body_entered.connect(_on_trigger_entered)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _on_trigger_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	if _is_active or _is_cleared:
		return
	_is_active = true
	_spawn_bandits()


func _spawn_bandits() -> void:
	var enemy_types := _get_enemy_composition()
	var spawn_positions := _get_spawn_positions()

	for i in enemy_types.size():
		var enemy := _create_enemy(enemy_types[i])
		if enemy:
			var pos := spawn_positions[i % spawn_positions.size()]
			enemy.position = pos
			add_child(enemy)
			_enemies_alive += 1
			if enemy.has_signal("defeated"):
				enemy.defeated.connect(_on_enemy_defeated)


func _get_enemy_composition() -> Array[String]:
	match threat_level:
		1:
			return ["StreetBrute", "StreetBrute"]
		2:
			return ["StreetBrute", "StreetBrute", "RiotEnforcer"]
		3:
			return ["RiotEnforcer", "RiotEnforcer", "RazorHound"]
		_:
			return ["RiotEnforcer", "RiotEnforcer", "RazorHound", "StreetBrute"]


func _get_spawn_positions() -> Array[Vector2]:
	if spawn_points:
		var positions: Array[Vector2] = []
		for child in spawn_points.get_children():
			if child is Marker2D:
				positions.append(child.global_position)
		if positions.size() > 0:
			return positions
	# Fallback positions relative to this node
	return [
		global_position + Vector2(80, 0),
		global_position + Vector2(120, 0),
		global_position + Vector2(160, 0),
		global_position + Vector2(200, 0),
	]


func _create_enemy(enemy_type: String) -> Node2D:
	var script_map := {
		"StreetBrute": "res://scripts/enemy/street_brute.gd",
		"RiotEnforcer": "res://scripts/enemy/riot_enforcer.gd",
		"RazorHound": "res://scripts/enemy/razor_hound.gd",
	}
	if not script_map.has(enemy_type):
		return null

	var enemy := CharacterBody2D.new()
	enemy.set_script(load(script_map[enemy_type]))
	enemy.name = enemy_type + "_" + str(randi() % 1000)
	enemy.collision_layer = 2
	enemy.collision_mask = 4

	# Sprite
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -12)
	# Don't assign texture here — let _setup_sprite() in enemy_base.gd handle it
	enemy.add_child(sprite)

	# Collision
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	col.position = Vector2(0, -12)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 24) if enemy_type != "RazorHound" else Vector2(12, 12)
	col.shape = shape
	enemy.add_child(col)

	# AnimationPlayer
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	enemy.add_child(anim)

	return enemy


func _on_enemy_defeated(_xp: int, _cash: int) -> void:
	_enemies_alive -= 1
	if _enemies_alive <= 0 and not _is_cleared:
		_clear_roadblock()


func _clear_roadblock() -> void:
	_is_cleared = true
	_is_active = false
	_remove_barrier()

	# Persist cleared state via LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and not leg_mgr.current_leg_id.is_empty():
		var state: Dictionary = leg_mgr.leg_states.get(leg_mgr.current_leg_id, {})
		var broken: Array = state.get("roadblocks_broken", [])
		if not broken.has(roadblock_id):
			broken.append(roadblock_id)
			state["roadblocks_broken"] = broken
			leg_mgr.leg_states[leg_mgr.current_leg_id] = state

	roadblock_cleared.emit()


func _remove_barrier() -> void:
	if barrier:
		barrier.queue_free()
