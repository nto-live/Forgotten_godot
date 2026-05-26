# scripts/encounters/mountain_road_wolf_pack.gd
# One-time encounter: Wolf Pack combat gauntlet near tile 45 on the Mountain Road leg.
# Spawns wolf enemies that must all be defeated to resolve the encounter.
class_name MountainRoadWolfPack
extends Node2D

signal encounter_resolved
signal encounter_failed

const ENCOUNTER_ID := "mountain_road_wolf_pack"
const NPC_ID := "mountain_road_wolf_pack"

## Number of wolves to spawn.
@export var wolf_count := 4

@onready var trigger_area: Area2D = $TriggerArea
@onready var spawn_points: Node2D = $SpawnPoints

var _is_resolved := false
var _is_active := false
var _enemies_alive := 0


func _ready() -> void:
	# Check if already resolved
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.is_resolved(NPC_ID):
		_is_resolved = true
		queue_free()
		return

	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.is_encounter_cleared("mountain_road", ENCOUNTER_ID):
		_is_resolved = true
		queue_free()
		return

	if trigger_area:
		trigger_area.body_entered.connect(_on_trigger_entered)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _on_trigger_entered(body: Node2D) -> void:
	if not body is PlayerSideScroller:
		return
	if _is_active or _is_resolved:
		return
	_is_active = true
	_spawn_wolves()


func _spawn_wolves() -> void:
	var positions := _get_spawn_positions()
	for i in wolf_count:
		var wolf := _create_wolf()
		if wolf:
			wolf.position = positions[i % positions.size()]
			add_child(wolf)
			_enemies_alive += 1
			if wolf.has_signal("defeated"):
				wolf.defeated.connect(_on_wolf_defeated)


func _get_spawn_positions() -> Array[Vector2]:
	if spawn_points:
		var positions: Array[Vector2] = []
		for child in spawn_points.get_children():
			if child is Marker2D:
				positions.append(child.global_position)
		if positions.size() > 0:
			return positions
	# Fallback positions
	return [
		global_position + Vector2(60, 0),
		global_position + Vector2(100, 0),
		global_position + Vector2(140, 0),
		global_position + Vector2(180, 0),
	]


func _create_wolf() -> Node2D:
	# Use RazorHound as the wolf enemy type (closest existing enemy)
	var enemy := CharacterBody2D.new()
	var script_path := "res://scripts/enemy/razor_hound.gd"
	if ResourceLoader.exists(script_path):
		enemy.set_script(load(script_path))
	enemy.name = "Wolf_" + str(randi() % 1000)
	enemy.collision_layer = 2
	enemy.collision_mask = 4

	# Sprite
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -6)
	# Don't assign texture here — let _setup_sprite() in enemy_base.gd handle it
	enemy.add_child(sprite)

	# Collision
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	col.position = Vector2(0, -6)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14, 12)
	col.shape = shape
	enemy.add_child(col)

	# AnimationPlayer
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	enemy.add_child(anim)

	return enemy


func _on_wolf_defeated(_xp: int, _cash: int) -> void:
	_enemies_alive -= 1
	if _enemies_alive <= 0 and not _is_resolved:
		_resolve()


func _resolve() -> void:
	_is_resolved = true
	_is_active = false

	# Mark resolved in PlacementRegistry
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry:
		registry.mark_resolved(NPC_ID)

	# Mark encounter cleared in LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_encounter_cleared(ENCOUNTER_ID)

	encounter_resolved.emit()
