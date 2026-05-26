# scripts/pois/billboard_graveyard.gd
# Billboard Graveyard POI for the Country Road leg.
# Contains 3 looted-once caches hidden among fallen billboards.
# Each cache can only be looted once per save file.
class_name BillboardGraveyard
extends Node2D

signal cache_looted(cache_id: String)
signal all_caches_looted

const POI_ID := "billboard_graveyard"
const CACHE_IDS := ["billboard_cache_a", "billboard_cache_b", "billboard_cache_c"]

@export var interaction_range := 24.0

@onready var cache_a: Area2D = $CacheA
@onready var cache_b: Area2D = $CacheB
@onready var cache_c: Area2D = $CacheC

var _looted_caches: Array[String] = []
var _player_in_cache: String = ""


func _ready() -> void:
	# Load previously looted caches from LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		for cache_id in CACHE_IDS:
			var state: Dictionary = leg_mgr.leg_states.get("country_road", {})
			var looted: Array = state.get("caches_looted", [])
			if looted.has(cache_id):
				_looted_caches.append(cache_id)

	# Setup cache trigger areas
	_setup_cache(cache_a, CACHE_IDS[0])
	_setup_cache(cache_b, CACHE_IDS[1])
	_setup_cache(cache_c, CACHE_IDS[2])

	# Hide already-looted caches visually
	_update_visuals()


func _process(_delta: float) -> void:
	if _player_in_cache.is_empty():
		return
	if Input.is_action_just_pressed("interact"):
		_loot_cache(_player_in_cache)


func _setup_cache(area: Area2D, cache_id: String) -> void:
	if area == null:
		return
	area.monitoring = true
	area.collision_layer = 0
	area.collision_mask = 1  # Player layer
	area.body_entered.connect(_on_cache_body_entered.bind(cache_id))
	area.body_exited.connect(_on_cache_body_exited.bind(cache_id))


func _on_cache_body_entered(body: Node2D, cache_id: String) -> void:
	if body is PlayerSideScroller:
		if not _looted_caches.has(cache_id):
			_player_in_cache = cache_id


func _on_cache_body_exited(body: Node2D, cache_id: String) -> void:
	if body is PlayerSideScroller:
		if _player_in_cache == cache_id:
			_player_in_cache = ""


func _loot_cache(cache_id: String) -> void:
	if _looted_caches.has(cache_id):
		return

	_looted_caches.append(cache_id)
	_player_in_cache = ""

	# Mark cache as looted in LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_cache_looted(cache_id)

	# Grant loot to the player
	_grant_loot(cache_id)

	# Update visuals
	_update_visuals()

	cache_looted.emit(cache_id)

	# Check if all caches are looted
	if _looted_caches.size() >= CACHE_IDS.size():
		all_caches_looted.emit()


func _grant_loot(cache_id: String) -> void:
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats == null:
		return

	# Each cache has different loot
	match cache_id:
		"billboard_cache_a":
			if player_stats.has_method("add_coins"):
				player_stats.add_coins(50)
			_show_loot_message("Found 50 coins hidden behind a faded cola ad.")
		"billboard_cache_b":
			if player_stats.has_method("add_item"):
				player_stats.add_item("rusty_crowbar")
			_show_loot_message("Found a rusty crowbar wedged in the billboard frame.")
		"billboard_cache_c":
			if player_stats.has_method("add_item"):
				player_stats.add_item("road_map_fragment")
			if player_stats.has_method("add_coins"):
				player_stats.add_coins(25)
			_show_loot_message("Found a road map fragment and 25 coins in a rusted lockbox.")


func _show_loot_message(msg: String) -> void:
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message(msg)


func _update_visuals() -> void:
	# Dim looted caches
	if cache_a and _looted_caches.has(CACHE_IDS[0]):
		cache_a.modulate = Color(0.5, 0.5, 0.5, 0.6)
	if cache_b and _looted_caches.has(CACHE_IDS[1]):
		cache_b.modulate = Color(0.5, 0.5, 0.5, 0.6)
	if cache_c and _looted_caches.has(CACHE_IDS[2]):
		cache_c.modulate = Color(0.5, 0.5, 0.5, 0.6)
