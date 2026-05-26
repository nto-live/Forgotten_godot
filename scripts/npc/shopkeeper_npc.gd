# scripts/npc/shopkeeper_npc.gd
# ShopkeeperNPC — NPCBase subclass that provides shop functionality.
# Uses DialogueUI in MODE_SHOP mode and RelationshipTracker for tier-gated items.
class_name ShopkeeperNPC
extends "res://scripts/npc/npc_base.gd"

## The shopkeeper's inventory of items for sale.
@export var inventory: Array[ShopInventoryEntry] = []

## Whether the shop is currently open for business.
@export var shop_open: bool = true

## Optional: currency type this shop accepts ("coins" or "ticket_stubs").
@export var accepted_currency: String = "coins"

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


## Override interact to open shop after dialogue.
func interact() -> void:
	# Run normal dialogue first
	super.interact()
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

	# Check player can afford it
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats == null:
		return false

	var can_afford := false
	if entry.currency == "ticket_stubs":
		if player_stats.has_method("get_ticket_stubs"):
			can_afford = player_stats.get_ticket_stubs() >= entry.price
	else:
		if player_stats.has_method("get_coins"):
			can_afford = player_stats.get_coins() >= entry.price

	if not can_afford:
		return false

	# Check relationship tier
	if not _meets_tier_requirement(entry.required_tier):
		return false

	# Deduct currency
	if entry.currency == "ticket_stubs":
		if player_stats.has_method("remove_ticket_stubs"):
			player_stats.remove_ticket_stubs(entry.price)
	else:
		if player_stats.has_method("remove_coins"):
			player_stats.remove_coins(entry.price)

	# Give item
	if player_stats.has_method("add_item"):
		player_stats.add_item(entry.item_id)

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
