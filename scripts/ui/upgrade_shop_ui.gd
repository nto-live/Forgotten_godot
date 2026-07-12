extends Control
## UI controller for the Red Orb upgrade shop.

signal upgrade_purchased(upgrade_id: String)

@export var upgrade_data: Array[UpgradeTier] = []

var _current_category: String = "abilities"
var _upgrades_purchased: Array[String] = []

@onready var category_tabs: TabBar = $CategoryTabs if has_node("CategoryTabs") else null
@onready var upgrade_list: VBoxContainer = $UpgradeList if has_node("UpgradeList") else null
@onready var balance_label: Label = $BalanceLabel if has_node("BalanceLabel") else null
@onready var description_label: Label = $DescriptionLabel if has_node("DescriptionLabel") else null


func _ready() -> void:
	_connect_signals()
	refresh_ui()


func open() -> void:
	visible = true
	refresh_ui()


func close() -> void:
	visible = false


func refresh_ui() -> void:
	_update_balance_display()
	_populate_upgrades()


func set_category(category: String) -> void:
	_current_category = category
	_populate_upgrades()


func purchase_upgrade(upgrade: UpgradeTier) -> bool:
	var stats := _get_player_stats()
	if stats == null:
		return false

	if not stats.can_afford(upgrade.cost_red_orbs):
		return false

	# Check if already purchased (by tier + stat combo)
	var upgrade_id := "%s_tier_%d" % [upgrade.stat_name, upgrade.tier]
	if upgrade_id in _upgrades_purchased:
		return false

	if stats.spend_red_orbs(upgrade.cost_red_orbs):
		_upgrades_purchased.append(upgrade_id)
		_apply_upgrade(stats, upgrade)
		_update_balance_display()
		_populate_upgrades()
		upgrade_purchased.emit(upgrade_id)
		return true

	return false


func is_purchased(upgrade: UpgradeTier) -> bool:
	var upgrade_id := "%s_tier_%d" % [upgrade.stat_name, upgrade.tier]
	return upgrade_id in _upgrades_purchased


func get_purchased_upgrades() -> Array[String]:
	return _upgrades_purchased


func load_purchased(purchased: Array) -> void:
	_upgrades_purchased.clear()
	for id in purchased:
		_upgrades_purchased.append(str(id))


# ---------------------------------------------------------------------------
# Internal
# ---------------------------------------------------------------------------

func _connect_signals() -> void:
	if category_tabs:
		category_tabs.tab_changed.connect(_on_tab_changed)


func _on_tab_changed(tab_index: int) -> void:
	match tab_index:
		0:
			set_category("abilities")
		1:
			set_category("vehicle")
		2:
			set_category("speed")
		_:
			set_category("abilities")


func _update_balance_display() -> void:
	var stats := _get_player_stats()
	if balance_label and stats:
		balance_label.text = "Red Orbs: %d" % stats.red_orbs


func _populate_upgrades() -> void:
	if upgrade_list == null:
		return

	# Clear existing children
	for child in upgrade_list.get_children():
		child.queue_free()

	# Filter upgrades by current category
	var filtered: Array[UpgradeTier] = []
	for upgrade in upgrade_data:
		if _matches_category(upgrade):
			filtered.append(upgrade)

	# Sort by tier
	filtered.sort_custom(func(a: UpgradeTier, b: UpgradeTier) -> bool: return a.tier < b.tier)

	# Create UI entries
	for upgrade in filtered:
		_create_upgrade_entry(upgrade)


func _matches_category(upgrade: UpgradeTier) -> bool:
	match _current_category:
		"abilities":
			return upgrade.stat_name.begins_with("ability_") or upgrade.stat_name == "luck"
		"vehicle":
			return upgrade.stat_name.begins_with("vehicle_")
		"speed":
			return upgrade.stat_name == "walk_speed" or upgrade.stat_name.begins_with("speed_")
		_:
			return true


func _create_upgrade_entry(upgrade: UpgradeTier) -> void:
	var hbox := HBoxContainer.new()
	upgrade_list.add_child(hbox)

	var info_label := Label.new()
	var desc_text := upgrade.description if upgrade.description != "" else "%s Tier %d" % [upgrade.stat_name, upgrade.tier]
	info_label.text = "%s — %d Orbs" % [desc_text, upgrade.cost_red_orbs]
	info_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(info_label)

	var buy_button := Button.new()
	var already_purchased := is_purchased(upgrade)
	var stats := _get_player_stats()
	var can_buy := stats != null and stats.can_afford(upgrade.cost_red_orbs) and not already_purchased

	if already_purchased:
		buy_button.text = "Owned"
		buy_button.disabled = true
	elif not can_buy:
		buy_button.text = "Buy"
		buy_button.disabled = true
	else:
		buy_button.text = "Buy"
		buy_button.disabled = false

	buy_button.pressed.connect(func() -> void: purchase_upgrade(upgrade))
	hbox.add_child(buy_button)


func _apply_upgrade(stats: PlayerStats, upgrade: UpgradeTier) -> void:
	match upgrade.stat_name:
		"walk_speed":
			stats.walk_speed_level += 1
			stats.speed_changed.emit(stats.walk_speed_level)
		"luck":
			stats.luck += int(upgrade.value)
			stats.luck_changed.emit(stats.luck)
		_:
			# Generic stat upgrades stored as metadata for other systems to read
			pass
	stats.stats_changed.emit()


func _get_player_stats() -> PlayerStats:
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and "player_stats" in game_mgr:
		return game_mgr.player_stats
	return null
