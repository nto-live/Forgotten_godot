extends Node
## Bandit Invasion System — Autoload managing threat escalation across the overworld.
## Tracks per-POI threat levels, spawns visual bandit waves, handles boss spawning,
## and manages the Woman kidnapping mechanic.

# --- Signals ---
signal threat_changed(col: int, row: int, new_threat: float)
signal woman_kidnapped(poi_col: int, poi_row: int)
signal woman_rescued
signal game_over_woman_dead
signal rescue_event_triggered(col: int, row: int, npc_id: String)

# --- Constants ---
const THREAT_MIN := 0.0
const THREAT_MAX := 5.0
const THREAT_TICK_INTERVAL := 30.0  # Seconds between passive threat increases
const THREAT_TICK_AMOUNT := 0.1
const WAVE_SPAWN_INTERVAL := 15.0  # Seconds between bandit wave spawns
const BANDIT_SPEED := 2.0 * 16.0  # 2 m/s in pixels (assuming 16px = 1m)
const BANDIT_ARRIVAL_THREAT := 0.05
const BOSS_SPAWN_THRESHOLD := 4.0
const BOSS_SPAWN_CHANCE := 0.30
const KIDNAP_THRESHOLD := 4.0
const KIDNAP_CHANCE := 0.30

# --- State ---
var _threat_levels: Dictionary = {}  # "col_row" -> float
var _poi_positions: Dictionary = {}  # "col_row" -> Vector2i
var _boss_present: Dictionary = {}   # "col_row" -> bool
var _boss_tiers: Dictionary = {}     # "col_row" -> int
var _active_rescue_events: Dictionary = {}  # "col_row" -> bool

var _woman_kidnapped := false
var _kidnapping_poi := Vector2i(-1, -1)
var _woman_dead := false

var _escalation_enabled := true
var _threat_timer := 0.0
var _wave_timer := 0.0

var _active_bandits: Array[Node2D] = []


# --- Lifecycle ---

func _ready() -> void:
	set_process(true)


func _process(delta: float) -> void:
	if not _escalation_enabled:
		return

	_threat_timer += delta
	_wave_timer += delta

	# Passive threat escalation
	if _threat_timer >= THREAT_TICK_INTERVAL:
		_threat_timer -= THREAT_TICK_INTERVAL
		_tick_threat()

	# Wave spawning
	if _wave_timer >= WAVE_SPAWN_INTERVAL:
		_wave_timer -= WAVE_SPAWN_INTERVAL
		_spawn_wave()

	# Move active bandits
	_update_bandits(delta)


# --- Public API ---

func initialize_pois(poi_list: Array[Vector2i]) -> void:
	_threat_levels.clear()
	_poi_positions.clear()
	_boss_present.clear()
	_boss_tiers.clear()
	_active_bandits.clear()
	_active_rescue_events.clear()
	_woman_kidnapped = false
	_kidnapping_poi = Vector2i(-1, -1)

	for poi in poi_list:
		var key := _make_key(poi.x, poi.y)
		_threat_levels[key] = 0.0
		_poi_positions[key] = poi
		_boss_present[key] = false
		_boss_tiers[key] = 0


func get_poi_threat(col: int, row: int) -> float:
	var key := _make_key(col, row)
	if _threat_levels.has(key):
		return _threat_levels[key]
	return 0.0


func set_poi_threat(col: int, row: int, value: float) -> void:
	var key := _make_key(col, row)
	if not _threat_levels.has(key):
		return
	var clamped := clampf(value, THREAT_MIN, THREAT_MAX)
	_threat_levels[key] = clamped
	threat_changed.emit(col, row, clamped)
	_check_kidnap(col, row, clamped)
	_check_boss_spawn(col, row, clamped)


func clear_poi_threat(col: int, row: int) -> void:
	var key := _make_key(col, row)
	if _threat_levels.has(key):
		_threat_levels[key] = 0.0
		_boss_present[key] = false
		_boss_tiers[key] = 0
		threat_changed.emit(col, row, 0.0)


func get_threat_tier(col: int, row: int) -> int:
	var threat := get_poi_threat(col, row)
	return int(threat)


func get_average_threat() -> float:
	if _threat_levels.is_empty():
		return 0.0
	var total := 0.0
	for val in _threat_levels.values():
		total += val
	return total / _threat_levels.size()



func get_threat_color(threat: float) -> Color:
	if threat >= 5.0:
		# Red with pulsing (caller can animate the "!" indicator)
		return Color(1.0, 0.0, 0.0)
	elif threat >= 4.0:
		return Color(1.0, 0.0, 0.0)
	elif threat >= 3.0:
		return Color(1.0, 0.6, 0.0)
	elif threat >= 2.0:
		return Color(1.0, 1.0, 0.0)
	elif threat >= 1.0:
		return Color(0.75, 0.75, 0.75)
	else:
		return Color(1.0, 1.0, 1.0)


func has_boss_at(col: int, row: int) -> bool:
	var key := _make_key(col, row)
	return _boss_present.get(key, false)


func get_boss_tier(col: int, row: int) -> int:
	var key := _make_key(col, row)
	return _boss_tiers.get(key, 0)


func is_woman_kidnapped() -> bool:
	return _woman_kidnapped


func get_kidnapping_poi() -> Vector2i:
	return _kidnapping_poi


func set_escalation_enabled(enabled: bool) -> void:
	_escalation_enabled = enabled


func on_poi_cleared(col: int, row: int) -> void:
	clear_poi_threat(col, row)
	# Rescue the woman if she was kidnapped at this POI
	if _woman_kidnapped and _kidnapping_poi == Vector2i(col, row):
		_woman_kidnapped = false
		_kidnapping_poi = Vector2i(-1, -1)
		woman_rescued.emit()


func reset_state() -> void:
	## Fully resets all bandit invasion state for a new game.
	_threat_levels.clear()
	_poi_positions.clear()
	_boss_present.clear()
	_boss_tiers.clear()
	_active_rescue_events.clear()
	_woman_kidnapped = false
	_kidnapping_poi = Vector2i(-1, -1)
	_woman_dead = false
	_escalation_enabled = true
	_threat_timer = 0.0
	_wave_timer = 0.0
	for bandit in _active_bandits:
		if is_instance_valid(bandit):
			bandit.queue_free()
	_active_bandits.clear()


# --- Internal ---

func _make_key(col: int, row: int) -> String:
	return "%d_%d" % [col, row]


func _tick_threat() -> void:
	for key in _threat_levels.keys():
		var current: float = _threat_levels[key]
		if current < THREAT_MAX:
			# All POIs slowly escalate (bandits are always encroaching)
			var new_val := minf(current + THREAT_TICK_AMOUNT, THREAT_MAX)
			_threat_levels[key] = new_val
			var poi: Vector2i = _poi_positions[key]
			threat_changed.emit(poi.x, poi.y, new_val)
			_check_kidnap(poi.x, poi.y, new_val)
			_check_boss_spawn(poi.x, poi.y, new_val)
			_check_rescue_event(poi.x, poi.y, new_val)


func _spawn_wave() -> void:
	for key in _threat_levels.keys():
		var threat: float = _threat_levels[key]
		if threat <= 0.0:
			continue

		var poi: Vector2i = _poi_positions[key]
		var bandit_count := _get_bandit_count_for_threat(threat)

		for i in range(bandit_count):
			_spawn_bandit_visual(poi)


func _get_bandit_count_for_threat(threat: float) -> int:
	# Scale: 1 bandit per threat tier, minimum 1 if threat > 0
	if threat <= 0.0:
		return 0
	return maxi(1, int(threat))


func _spawn_bandit_visual(target_poi: Vector2i) -> void:
	# Create a simple red sprite as a visual indicator
	var bandit := Node2D.new()
	bandit.name = "BanditVisual"

	var sprite := Sprite2D.new()
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.8, 0.1, 0.1))
	# Add a darker outline for visibility
	for x in range(8):
		img.set_pixel(x, 0, Color(0.4, 0.0, 0.0))
		img.set_pixel(x, 7, Color(0.4, 0.0, 0.0))
	for y in range(8):
		img.set_pixel(0, y, Color(0.4, 0.0, 0.0))
		img.set_pixel(7, y, Color(0.4, 0.0, 0.0))

	var tex := ImageTexture.create_from_image(img)
	sprite.texture = tex
	bandit.add_child(sprite)

	# Spawn at a random offset from the POI (edge of screen)
	var spawn_offset := Vector2(
		randf_range(-200.0, 200.0),
		randf_range(-100.0, 100.0)
	)
	bandit.position = Vector2(
		target_poi.x * 2560.0 + 1280.0 + spawn_offset.x,
		target_poi.y * 480.0 + 240.0 + spawn_offset.y
	)

	# Store target position for movement
	var target_pos := Vector2(
		target_poi.x * 2560.0 + 1280.0,
		target_poi.y * 480.0 + 240.0
	)
	bandit.set_meta("target_pos", target_pos)
	bandit.set_meta("target_poi", target_poi)

	# Add to scene tree if possible
	var tree := get_tree()
	if tree and tree.current_scene:
		tree.current_scene.add_child(bandit)
		_active_bandits.append(bandit)


func _update_bandits(delta: float) -> void:
	var to_remove: Array[int] = []

	for i in range(_active_bandits.size()):
		var bandit: Node2D = _active_bandits[i]
		if not is_instance_valid(bandit):
			to_remove.append(i)
			continue

		var target_pos: Vector2 = bandit.get_meta("target_pos")
		var direction := (target_pos - bandit.position).normalized()
		bandit.position += direction * BANDIT_SPEED * delta

		# Check if arrived
		if bandit.position.distance_to(target_pos) < 4.0:
			var target_poi: Vector2i = bandit.get_meta("target_poi")
			_on_bandit_arrived(target_poi)
			bandit.queue_free()
			to_remove.append(i)

	# Remove in reverse order to preserve indices
	to_remove.reverse()
	for idx in to_remove:
		if idx < _active_bandits.size():
			_active_bandits.remove_at(idx)


func _on_bandit_arrived(poi: Vector2i) -> void:
	var key := _make_key(poi.x, poi.y)
	if _threat_levels.has(key):
		var current: float = _threat_levels[key]
		var new_val := minf(current + BANDIT_ARRIVAL_THREAT, THREAT_MAX)
		_threat_levels[key] = new_val
		threat_changed.emit(poi.x, poi.y, new_val)
		_check_kidnap(poi.x, poi.y, new_val)
		_check_boss_spawn(poi.x, poi.y, new_val)


func _check_boss_spawn(col: int, row: int, threat: float) -> void:
	if threat < BOSS_SPAWN_THRESHOLD:
		return
	var key := _make_key(col, row)
	if _boss_present.get(key, false):
		return  # Already has a boss
	if randf() < BOSS_SPAWN_CHANCE:
		_boss_present[key] = true
		_boss_tiers[key] = _calculate_boss_tier(threat)


func _calculate_boss_tier(threat: float) -> int:
	# Tier scales with threat: 4.0-4.49 = tier 1, 4.5-4.99 = tier 2, 5.0 = tier 3
	if threat >= 5.0:
		return 3
	elif threat >= 4.5:
		return 2
	else:
		return 1


func _check_kidnap(col: int, row: int, threat: float) -> void:
	if _woman_kidnapped:
		return  # Already kidnapped
	if threat < KIDNAP_THRESHOLD:
		return
	if _woman_dead:
		game_over_woman_dead.emit()
		return
	if randf() < KIDNAP_CHANCE:
		_woman_kidnapped = true
		_kidnapping_poi = Vector2i(col, row)
		woman_kidnapped.emit(col, row)


func _check_rescue_event(col: int, row: int, threat: float) -> void:
	if threat < 3.0:
		return
	var key := _make_key(col, row)
	if _active_rescue_events.has(key):
		return  # Already has an active rescue event on this screen
	# Check for living NPCs on this screen
	var living_npc_id := _pick_living_npc_for_rescue(col, row)
	if living_npc_id.is_empty():
		return  # No living NPCs on this screen
	if randf() >= 0.20:
		return  # 20% chance per tick
	_active_rescue_events[key] = true
	rescue_event_triggered.emit(col, row, living_npc_id)


func _pick_living_npc_for_rescue(col: int, row: int) -> String:
	## Queries PlacementRegistry for living NPCs on the given screen.
	## Returns a random living NPC's ID, or empty string if none found.
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry == null:
		return ""

	var placements: Array = registry.get_placements_for_screen("city_center", col, row)
	var living: Array[String] = []

	var rescue_mgr = get_node_or_null("/root/RescueEventManager")
	for entry in placements:
		var npc_id: String = entry.get("npc_id", "")
		if npc_id.is_empty():
			continue
		# Skip dead NPCs if RescueEventManager is available
		if rescue_mgr and rescue_mgr.is_npc_dead(npc_id):
			continue
		living.append(npc_id)

	if living.is_empty():
		return ""

	return living[randi() % living.size()]
