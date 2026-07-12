class_name SecretArea
extends Area2D
## Hidden area that rewards the player on discovery.
## Place in side-scrolling levels. Triggers on overlap or via breakable wall.

signal secret_discovered(secret_id: String)

enum SecretType { HIDDEN_ROOM, HIDDEN_PATH, COLLECTIBLE_CACHE }
enum DiscoveryTrigger { BREAKABLE_WALL, FAKE_WALL, HIDDEN_PLATFORM }

@export var secret_id: String = ""
@export var secret_type: SecretType = SecretType.HIDDEN_ROOM
@export var discovery_trigger: DiscoveryTrigger = DiscoveryTrigger.FAKE_WALL
@export var reward_type: String = "red_orbs"  # "red_orbs", "item", "lore"
@export var reward_amount: int = 50

var _discovered := false
var _hint_active := false
var _hint_tween: Tween = null

## Detection radius for luck-based hint checks.
const HINT_CHECK_RADIUS := 80.0
const HINT_CHECK_INTERVAL := 2.0


func _ready() -> void:
	add_to_group("secret_areas")
	collision_layer = 0
	collision_mask = 1  # Player layer
	monitoring = true

	if discovery_trigger == DiscoveryTrigger.FAKE_WALL:
		body_entered.connect(_on_body_entered)
	elif discovery_trigger == DiscoveryTrigger.HIDDEN_PLATFORM:
		body_entered.connect(_on_body_entered)

	# Start periodic luck-based hint check
	_start_luck_hint_check()


func _on_body_entered(body: Node2D) -> void:
	if _discovered:
		return
	if not body is PlayerSideScroller:
		return
	discover()


## Called externally (e.g. by BreakableWall) or by overlap trigger.
func discover() -> void:
	if _discovered:
		return
	_discovered = true

	_reveal_area()
	_grant_rewards()
	secret_discovered.emit(secret_id)

	# Register with LegManager stage tracking
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and leg_mgr.has_method("mark_secret_found"):
		var stage_id := _get_current_stage_id()
		leg_mgr.mark_secret_found(stage_id, secret_id)


func _reveal_area() -> void:
	# Make hidden children visible
	for child in get_children():
		if child is Node2D:
			child.visible = true

	# Play discovery sound
	AudioManager.play_sfx("coin")


func _grant_rewards() -> void:
	var stats := GameManager.player_stats
	if not stats:
		return

	match reward_type:
		"red_orbs":
			stats.red_orbs += reward_amount
		"cash":
			stats.add_cash(reward_amount)
		"item":
			# Grant item via InventoryManager
			var inv_mgr = get_node_or_null("/root/InventoryManager")
			if inv_mgr and inv_mgr.has_method("add_item"):
				inv_mgr.add_item(secret_id, reward_amount)


func _get_current_stage_id() -> String:
	var leg_mgr = get_node_or_null("/root/LegManager")
	if leg_mgr and not leg_mgr.current_leg_id.is_empty():
		return leg_mgr.current_leg_id
	return ""


# ---------------------------------------------------------------------------
# Luck-Based Hint System
# ---------------------------------------------------------------------------

func _start_luck_hint_check() -> void:
	while not _discovered:
		await get_tree().create_timer(HINT_CHECK_INTERVAL).timeout
		if _discovered:
			break
		_check_luck_hint()


func _check_luck_hint() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player: Node2D = players[0] as Node2D
	if player == null:
		return

	var distance := global_position.distance_to(player.global_position)
	if distance > HINT_CHECK_RADIUS:
		_hide_hint()
		return

	# Check luck-based discovery roll
	var stats := GameManager.player_stats
	if not stats:
		return
	var luck: int = stats.luck if "luck" in stats else 1
	if LuckSystem.roll_secret_discovery(luck):
		_show_hint(luck)
	else:
		_hide_hint()


func _show_hint(luck_value: int) -> void:
	if _hint_active:
		return
	_hint_active = true

	# Hint visibility scales with luck — higher luck = more visible shimmer
	var alpha := clampf(float(luck_value) * 0.08, 0.15, 0.6)

	if _hint_tween:
		_hint_tween.kill()
	_hint_tween = create_tween().set_loops()
	_hint_tween.tween_property(self, "modulate", Color(1.2, 1.2, 1.4, alpha), 0.6)
	_hint_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, alpha * 0.5), 0.6)


func _hide_hint() -> void:
	if not _hint_active:
		return
	_hint_active = false
	if _hint_tween:
		_hint_tween.kill()
		_hint_tween = null
	modulate = Color.WHITE
