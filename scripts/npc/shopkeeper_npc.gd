# scripts/npc/shopkeeper_npc.gd
# ShopkeeperNPC — NPCBase subclass that provides shop functionality.
# Uses DialogueUI in MODE_SHOP mode and RelationshipTracker for tier-gated items.
class_name ShopkeeperNPC
extends "res://scripts/npc/npc_base.gd"

## The shopkeeper's inventory of items for sale.
@export var inventory: Array[ShopInventoryEntry] = []

## Whether the shop is currently open for business.
@export var shop_open: bool = true

## Optional: currency type this shop accepts ("coins", "ticket_stubs", or "red_orbs").
@export var accepted_currency: String = "coins"

## Path to an external inventory data file (JSON). If set, inventory is loaded from here.
@export var inventory_file: String = ""

## Signal emitted when a purchase is completed.
signal item_purchased(item_id: String, price: int)

## Signal emitted when the shop is opened.
signal shop_opened()

## Signal emitted when the shop is closed.
signal shop_closed()


func _ready() -> void:
	super._ready()
	# Ensure shopkeeper role is set
	if not has_role("Shopkeeper"):
		roles.append("Shopkeeper")
	# Load inventory from data file if specified
	if not inventory_file.is_empty():
		_load_inventory_from_file()


## Override start_interaction to open shop after dialogue.
func start_interaction() -> void:
	# Run normal dialogue first
	super.start_interaction()
	# Shop opening is triggered by dialogue effect or direct call
	# The DialogueManager will call open_shop() via effect if configured


## Open the shop UI for the player.
func open_shop() -> void:
	if not shop_open:
		return

	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui == null:
		push_warning("ShopkeeperNPC: DialogueUI not found.")
		return

	# Get current relationship tier for item gating
	var available_items := _get_available_items()

	if dialogue_ui.has_method("show_shop"):
		dialogue_ui.show_shop(npc_id, npc_name, available_items, accepted_currency)
		shop_opened.emit()


## Close the shop UI.
func close_shop() -> void:
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("close_shop"):
		dialogue_ui.close_shop()
	shop_closed.emit()


## Process a purchase attempt. Returns true if successful.
func try_purchase(item_id: String) -> bool:
	var entry := _find_item(item_id)
	if entry == null:
		return false

	if not entry.available:
		return false

	if entry.stock == 0:
		return false

	# Check relationship tier
	if not _meets_tier_requirement(entry.required_tier):
		return false

	# Check player can afford it
	var stats: PlayerStats = GameManager.player_stats
	var can_afford := false
	var currency := entry.currency if not entry.currency.is_empty() else accepted_currency

	if stats:
		match currency:
			"red_orbs":
				can_afford = stats.red_orbs >= entry.price
			"ticket_stubs":
				if stats.has_method("get_ticket_stubs"):
					can_afford = stats.get_ticket_stubs() >= entry.price
			_:  # "coins" or default
				can_afford = stats.cash >= entry.price

	if not can_afford:
		return false

	# Deduct currency
	if stats:
		match currency:
			"red_orbs":
				stats.spend_red_orbs(entry.price)
			"ticket_stubs":
				if stats.has_method("remove_ticket_stubs"):
					stats.remove_ticket_stubs(entry.price)
			_:
				stats.cash -= entry.price

	# Give item
	if stats and stats.has_method("add_item"):
		stats.add_item(entry.item_id)

	# Reduce stock
	if entry.stock > 0:
		entry.stock -= 1
		if entry.stock == 0:
			entry.available = false

	item_purchased.emit(item_id, entry.price)
	return true


## Get items available at the current relationship tier.
func _get_available_items() -> Array[ShopInventoryEntry]:
	var available: Array[ShopInventoryEntry] = []
	for entry in inventory:
		if entry.available and (entry.stock != 0) and _meets_tier_requirement(entry.required_tier):
			available.append(entry)
	return available


## Check if the player meets the required relationship tier for an item.
func _meets_tier_requirement(required_tier: String) -> bool:
	if required_tier == "Stranger":
		return true

	var tracker = get_node_or_null("/root/RelationshipTracker")
	if tracker == null:
		return true  # No tracker = no gating

	if tracker.has_method("get_tier"):
		var current_tier: String = tracker.get_tier(npc_id)
		var tier_order := ["Stranger", "Known", "Friendly", "Trusted", "Ally"]
		var current_idx := tier_order.find(current_tier)
		var required_idx := tier_order.find(required_tier)
		return current_idx >= required_idx

	return true


## Find an inventory entry by item_id.
func _find_item(item_id: String) -> ShopInventoryEntry:
	for entry in inventory:
		if entry.item_id == item_id:
			return entry
	return null


# ---------------------------------------------------------------------------
# Data-Driven Inventory
# ---------------------------------------------------------------------------

## Loads inventory from an external JSON file.
func _load_inventory_from_file() -> void:
	var file := FileAccess.open(inventory_file, FileAccess.READ)
	if not file:
		push_warning("ShopkeeperNPC: Could not open inventory file '%s'" % inventory_file)
		return

	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	if error != OK:
		push_warning("ShopkeeperNPC: JSON parse error in '%s'" % inventory_file)
		return

	var data = json.data
	if data is Dictionary and data.has("items"):
		_parse_inventory_items(data["items"])
	elif data is Array:
		_parse_inventory_items(data)


## Parses inventory item entries from JSON data.
func _parse_inventory_items(items: Array) -> void:
	for item_data in items:
		if item_data is Dictionary:
			var entry := ShopInventoryEntry.new()
			entry.item_id = item_data.get("item_id", "")
			entry.price = int(item_data.get("price", 0))
			entry.stock = int(item_data.get("stock", -1))
			entry.available = bool(item_data.get("available", true))
			entry.currency = item_data.get("currency", accepted_currency)
			entry.required_tier = item_data.get("required_tier", "Stranger")
			# Check flag-based availability
			var required_flag: String = item_data.get("required_flag", "")
			if not required_flag.is_empty():
				if not GameManager.has_meta(required_flag) or not GameManager.get_meta(required_flag):
					entry.available = false
			inventory.append(entry)


## Refreshes dynamic inventory based on current game state/flags.
## Call this when game progress changes to update available items.
func refresh_inventory() -> void:
	for entry in inventory:
		# Re-check flag-based availability if the entry has metadata
		if entry.has_meta("required_flag"):
			var flag: String = entry.get_meta("required_flag")
			if not flag.is_empty():
				entry.available = GameManager.has_meta(flag) and GameManager.get_meta(flag)
