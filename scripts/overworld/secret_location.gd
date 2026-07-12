# scripts/overworld/secret_location.gd
# SecretLocation — placed out-of-bounds on overworld screens. When the player
# walks into the hidden area (or triggers a luck-based reveal), transitions
# to an interior scene with unique content.
extends Area2D

## Emitted when this secret location is discovered by the player.
signal secret_discovered(location_id: String)

## Unique identifier for this secret location.
@export var location_id: String = ""

## The interior scene to load when the player enters this secret.
@export var interior_scene: PackedScene = null

## How this secret is discovered: "walk" (hidden area), "luck" (random chance),
## or "quest" (requires quest flag).
@export var discovery_type: String = "walk"

## Display name for UI/save purposes.
@export var display_name: String = ""

## Whether this secret has been discovered in the current session.
var is_discovered: bool = false

## Luck-based discovery chance (0.0 to 1.0). Only used when discovery_type == "luck".
@export var luck_chance: float = 0.1


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_restore_discovery_state()
	# Connect secret_discovered to GameManager so discoveries are persisted in save data.
	secret_discovered.connect(_on_secret_discovered)


## Records the discovery in GameManager's discovered_secrets meta array.
func _on_secret_discovered(loc_id: String) -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr == null:
		return
	var secrets: Array = []
	if game_mgr.has_meta("discovered_secrets"):
		secrets = game_mgr.get_meta("discovered_secrets")
	if loc_id not in secrets:
		secrets.append(loc_id)
		game_mgr.set_meta("discovered_secrets", secrets)


## Reads discovered_secrets from GameManager meta (populated by SaveManager on load)
## and sets is_discovered if this location_id is found. Runs within _ready() (1 frame).
func _restore_discovery_state() -> void:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr == null:
		return
	var secrets: Array = []
	if game_mgr.has_meta("discovered_secrets"):
		secrets = game_mgr.get_meta("discovered_secrets")
	if location_id in secrets:
		is_discovered = true


## Called when a physics body enters this area.
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if is_discovered:
		# Already discovered — just enter the interior.
		_enter_interior()
		return

	match discovery_type:
		"walk":
			_discover_and_enter()
		"luck":
			_try_luck_discovery()
		"quest":
			# Quest-based discovery is handled externally; if the player can
			# reach this area, the quest condition is already met.
			_discover_and_enter()
		_:
			_discover_and_enter()


## Marks the location as discovered and transitions to the interior.
func _discover_and_enter() -> void:
	is_discovered = true
	secret_discovered.emit(location_id)
	_enter_interior()


## Attempts a luck-based discovery. Uses player luck stat if available.
func _try_luck_discovery() -> void:
	var effective_chance := luck_chance

	# Boost chance with player luck stat if available.
	var stats = null
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "player_stats" in game_mgr:
		stats = game_mgr.player_stats
	if stats and "luck" in stats:
		effective_chance += stats.luck * 0.02

	var roll := randf()
	if roll <= effective_chance:
		_discover_and_enter()


## Transitions to the interior scene.
func _enter_interior() -> void:
	if interior_scene == null:
		push_warning("SecretLocation '%s': No interior_scene assigned." % location_id)
		return

	get_tree().change_scene_to_packed(interior_scene)
