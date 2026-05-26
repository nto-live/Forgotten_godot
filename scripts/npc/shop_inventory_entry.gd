# scripts/npc/shop_inventory_entry.gd
# ShopInventoryEntry — a single item available for purchase from a ShopkeeperNPC.
class_name ShopInventoryEntry
extends Resource

## The item_id as defined in GameConfig constants.
@export var item_id: String = ""

## Display name shown in the shop UI.
@export var display_name: String = ""

## Price in the shop's currency (coins or ticket stubs).
@export var price: int = 0

## Currency type: "coins" or "ticket_stubs".
@export var currency: String = "coins"

## Minimum relationship tier required to purchase (Stranger, Known, Friendly, Trusted, Ally).
@export var required_tier: String = "Stranger"

## Maximum stock available (-1 for unlimited).
@export var stock: int = -1

## Description shown in the shop UI.
@export var description: String = ""

## Whether this item is currently available for purchase.
@export var available: bool = true
