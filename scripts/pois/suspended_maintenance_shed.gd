# scripts/pois/suspended_maintenance_shed.gd
# Suspended Maintenance Shed POI for the Lift Cable leg.
# A looted-once cache containing supplies plus a lore notebook interaction.
# After looting, the cache is marked in LegManager and won't give items again.
# The lore notebook can be re-read on subsequent visits.
class_name SuspendedMaintenanceShed
extends Node2D

signal cache_looted
signal lore_viewed

const CACHE_ID := "suspended_maintenance_shed"
const POI_ID := "suspended_maintenance_shed"
const LORE_NPC_ID := "maintenance_shed_notebook"

## Items given on first loot.
@export var loot_items: Array[String] = ["health_potion", "ammo_pack", "repair_kit"]
## Cash reward on first loot.
@export var loot_cash := 75

@export var interaction_range := 24.0

@onready var trigger_area: Area2D = $TriggerArea
@onready var sprite: Sprite2D = $Sprite2D

var _player_in_range := false
var _is_looted := false


func _ready() -> void:
	# Check if already looted via LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		var state: Dictionary = leg_mgr.leg_states.get("lift_cable", {})
		var looted: Array = state.get("caches_looted", [])
		if looted.has(CACHE_ID):
			_is_looted = true
			_show_looted_visual()

	if trigger_area:
		trigger_area.body_entered.connect(_on_body_entered)
		trigger_area.body_exited.connect(_on_body_exited)
		trigger_area.monitoring = true
		trigger_area.collision_layer = 0
		trigger_area.collision_mask = 1  # Player layer


func _process(_delta: float) -> void:
	if not _player_in_range:
		return
	if Input.is_action_just_pressed("interact"):
		_interact()


func _on_body_entered(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = true


func _on_body_exited(body: Node2D) -> void:
	if body is PlayerSideScroller:
		_player_in_range = false


func _interact() -> void:
	if not _is_looted:
		_loot()
	else:
		_read_lore()


func _loot() -> void:
	_is_looted = true

	# Give items to the player
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats == null:
		player_stats = GameManager.player_stats

	if player_stats:
		for item_id in loot_items:
			if player_stats.has_method("add_item"):
				player_stats.add_item(item_id)
		if loot_cash > 0 and player_stats.has_method("add_cash"):
			player_stats.add_cash(loot_cash)

	# Mark cache as looted in LegManager
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr:
		leg_mgr.mark_cache_looted(CACHE_ID)

	# Show loot message
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Found supplies in the maintenance shed! A notebook catches your eye...")

	_show_looted_visual()
	cache_looted.emit()

	# Also show the lore after looting
	_read_lore()


func _read_lore() -> void:
	# Try to start lore dialogue through DialogueManager
	var started := DialogueManager.start_dialogue(LORE_NPC_ID)
	if not started:
		# Fallback: show a simple lore message
		var dialogue_ui = get_node_or_null("/root/DialogueUI")
		if dialogue_ui and dialogue_ui.has_method("show_message"):
			dialogue_ui.show_message("The notebook details maintenance logs from before the cable collapsed. The last entry reads: 'Generator failing. Motor seized. Need parts from both ends.'")
	lore_viewed.emit()


func _show_looted_visual() -> void:
	# Dim the sprite to indicate it's been looted
	if sprite:
		sprite.modulate = Color(0.5, 0.5, 0.5, 0.8)
