# scripts/npc/ally_npc.gd
# AllyNPC — NPCBase subclass that provides combat ally functionality.
# Allies follow the player in side-scroller levels and assist in combat.
class_name AllyNPC
extends "res://scripts/npc/npc_base.gd"

## Emitted when this ally is downed in combat.
signal ally_down(ally_id: String)

## Emitted when this ally is recruited.
signal ally_recruited(ally_id: String)

## Whether this ally is currently following the player.
@export var follow_player: bool = false

## Whether this ally has been recruited (persistent across saves).
@export var recruited: bool = false

## Combat stats
@export var ally_health: float = 100.0
@export var ally_max_health: float = 100.0
@export var ally_damage: float = 10.0
@export var ally_attack_range: float = 64.0
@export var ally_attack_cooldown: float = 1.0

## Movement
@export var follow_distance: float = 48.0
@export var follow_speed: float = 150.0

## Internal state
var _is_downed: bool = false
var _attack_timer: float = 0.0
var _target: Node2D = null


func _ready() -> void:
	super._ready()
	# Ensure ally role is set
	if not has_role("Ally"):
		roles.append("Ally")


func _physics_process(delta: float) -> void:
	if not follow_player or _is_downed:
		return

	_attack_timer = max(0.0, _attack_timer - delta)

	if _target and is_instance_valid(_target):
		_process_combat(delta)
	else:
		_process_follow(delta)


## Recruit this ally. Called when the player completes the recruitment condition.
func recruit() -> void:
	recruited = true
	ally_recruited.emit(npc_id)


## Start following the player (called when entering a combat level).
func start_following() -> void:
	if not recruited:
		return
	follow_player = true
	_is_downed = false
	ally_health = ally_max_health


## Stop following the player (called when leaving a combat level).
func stop_following() -> void:
	follow_player = false
	_target = null


## Called when this ally takes damage.
func take_damage(amount: float) -> void:
	if _is_downed:
		return

	ally_health -= amount
	if ally_health <= 0.0:
		ally_health = 0.0
		_on_downed()


## Assist in combat — find and attack nearby enemies.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()


## Override start_interaction for ally-specific dialogue.
func start_interaction() -> void:
	if not recruited:
		# Normal NPC interaction (recruitment dialogue)
		super.start_interaction()
	else:
		# Recruited ally interaction (status/dismiss dialogue)
		super.start_interaction()


func _process_follow(delta: float) -> void:
	var player = _get_player()
	if player == null:
		return

	var distance := global_position.distance_to(player.global_position)
	if distance > follow_distance:
		var direction := (player.global_position - global_position).normalized()
		global_position += direction * follow_speed * delta


func _process_combat(_delta: float) -> void:
	if _target == null or not is_instance_valid(_target):
		_target = null
		return

	var distance := global_position.distance_to(_target.global_position)
	if distance <= ally_attack_range:
		if _attack_timer <= 0.0:
			_perform_attack()
			_attack_timer = ally_attack_cooldown
	else:
		# Move toward target
		var direction := (_target.global_position - global_position).normalized()
		global_position += direction * follow_speed * _get_process_delta_time()


func _perform_attack() -> void:
	if _target and is_instance_valid(_target) and _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


func _find_target() -> void:
	# Find nearest enemy within range
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_dist := INF

	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to(enemy.global_position)
		if dist < nearest_dist and dist <= ally_attack_range * 2.0:
			nearest = enemy
			nearest_dist = dist

	_target = nearest


func _on_downed() -> void:
	_is_downed = true
	_target = null
	follow_player = false
	ally_down.emit(npc_id)


func _get_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0] as Node2D
	return null
