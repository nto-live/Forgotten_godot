# scripts/level/leg_enemy_spawner.gd
extends Node2D
## Spawns hard enemies along a traversal leg.
## Attach as a child of LegRoot. Enemies are placed at predefined positions
## and are NOT wave-gated — the player can fight or try to run past them.

## Which leg this spawner belongs to. Used to check if encounters were already cleared.
@export var leg_id: String = ""

## Difficulty tier: "hard" or "very_hard". Controls enemy types and count.
@export var difficulty: String = "hard"

## Spawn positions (local to this node). If empty, auto-generates positions.
@export var spawn_positions: Array[Vector2] = []

## Ground Y position for spawning enemies on the floor.
@export var ground_y: float = 320.0

# Enemy script paths
const ENEMY_SCRIPTS := {
	"RiotEnforcer": "res://scripts/enemy/riot_enforcer.gd",
	"BoneSoldier": "res://scripts/enemy/bone_soldier.gd",
	"SmokeMystic": "res://scripts/enemy/smoke_mystic.gd",
	"FloatingWatcher": "res://scripts/enemy/floating_watcher.gd",
	"ChainWhipper": "res://scripts/enemy/chain_whipper.gd",
	"MolotovJuggler": "res://scripts/enemy/molotov_juggler.gd",
	"MirrorPhantom": "res://scripts/enemy/mirror_phantom.gd",
	"FireballGunner": "res://scripts/enemy/fireball_gunner.gd",
	"MechHarpy": "res://scripts/enemy/mech_harpy.gd",
}

# Enemy type pools by difficulty
const HARD_ENEMIES := ["RiotEnforcer", "BoneSoldier", "SmokeMystic", "ChainWhipper", "MolotovJuggler"]
const VERY_HARD_ENEMIES := ["ChainWhipper", "MirrorPhantom", "FireballGunner", "MechHarpy", "FloatingWatcher", "SmokeMystic"]


func _ready() -> void:
	# Determine leg_id from LegManager if not set
	if leg_id.is_empty():
		var leg_mgr = get_node_or_null("/root/LegManager")
		if leg_mgr:
			leg_id = leg_mgr.current_leg_id
	
	call_deferred("_spawn_enemies")


func _spawn_enemies() -> void:
	var leg_mgr = get_node_or_null("/root/LegManager")
	
	# Generate spawn positions if none are exported
	if spawn_positions.is_empty():
		_generate_spawn_positions()
	
	var enemy_pool: Array
	var enemy_count: int
	
	if difficulty == "very_hard":
		enemy_pool = VERY_HARD_ENEMIES.duplicate()
		enemy_count = mini(spawn_positions.size(), 8)
	else:
		enemy_pool = HARD_ENEMIES.duplicate()
		enemy_count = mini(spawn_positions.size(), 6)
	
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(leg_id + "_enemies")
	
	for i in range(enemy_count):
		# Check if this specific encounter was already cleared
		var encounter_id := "leg_enemy_%d" % i
		if leg_mgr and leg_mgr.is_encounter_cleared(leg_id, encounter_id):
			continue
		
		var enemy_type: String = enemy_pool[rng.randi() % enemy_pool.size()]
		var pos: Vector2 = spawn_positions[i]
		
		var enemy := _create_enemy(enemy_type, encounter_id)
		if enemy:
			enemy.global_position = global_position + pos
			get_parent().add_child(enemy)


func _generate_spawn_positions() -> void:
	## Auto-generate evenly spaced positions along the leg.
	## Assumes the leg is ~1600px wide (standard leg width).
	var leg_width := 1400.0
	var start_x := 200.0  # Offset from west entrance
	var count := 8 if difficulty == "very_hard" else 6
	var spacing := (leg_width - 400.0) / float(count)
	
	for i in range(count):
		var x := start_x + spacing * float(i) + spacing * 0.5
		# Vary Y slightly above ground for interest
		var y_offset := -20.0 if (i % 3 == 0) else 0.0
		spawn_positions.append(Vector2(x, ground_y + y_offset))


func _create_enemy(type_name: String, encounter_id: String) -> CharacterBody2D:
	## Creates an enemy node with the given type script.
	var script_path: String = ENEMY_SCRIPTS.get(type_name, "")
	if script_path.is_empty() or not ResourceLoader.exists(script_path):
		# Fallback to a known enemy if the script doesn't exist
		script_path = ENEMY_SCRIPTS.get("RiotEnforcer", "")
		if script_path.is_empty() or not ResourceLoader.exists(script_path):
			push_warning("LegEnemySpawner: Cannot create enemy '%s'." % type_name)
			return null
	
	var enemy := CharacterBody2D.new()
	var script_res := load(script_path)
	if script_res == null:
		push_warning("LegEnemySpawner: Failed to load script for '%s'." % type_name)
		enemy.queue_free()
		return null
	
	enemy.set_script(script_res)
	enemy.name = type_name + "_" + encounter_id
	enemy.collision_layer = 2
	enemy.collision_mask = 4
	enemy.add_to_group("enemies")
	
	# Store encounter_id so we can mark it cleared on defeat
	enemy.set_meta("leg_encounter_id", encounter_id)
	
	# Connect defeated signal to mark the encounter as cleared
	if enemy.has_signal("defeated"):
		enemy.defeated.connect(_on_leg_enemy_defeated.bind(encounter_id))
	
	# Sprite placeholder
	var sprite := Sprite2D.new()
	sprite.name = "Sprite2D"
	sprite.position = Vector2(0, -12)
	enemy.add_child(sprite)
	
	# Collision shape
	var col := CollisionShape2D.new()
	col.name = "CollisionShape2D"
	col.position = Vector2(0, -12)
	var shape := RectangleShape2D.new()
	shape.size = Vector2(14.0, 28.0)
	col.shape = shape
	enemy.add_child(col)
	
	# AnimationPlayer (required by enemy scripts)
	var anim := AnimationPlayer.new()
	anim.name = "AnimationPlayer"
	enemy.add_child(anim)
	
	return enemy


func _on_leg_enemy_defeated(encounter_id: String) -> void:
	## Mark this encounter as permanently cleared so it doesn't respawn.
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_encounter_cleared(encounter_id)
