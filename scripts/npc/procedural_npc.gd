# scripts/npc/procedural_npc.gd
# ProceduralNPC — Inherits from ShopkeeperNPC and handles procedural setup of names, sprites,
# random shops, cursed particles, quest dialogue checks, and Destroyer rubble swap.
# Appearance is rendered by NPCAppearance (a child Node2D) using seeded procedural drawing,
# so each of the 1001 NPCs has a unique human silhouette, skin tone, hair style, and outfit.
class_name ProceduralNPC
extends "res://scripts/npc/shopkeeper_npc.gd"

var is_shattered := false

## Reference to the procedurally-drawn appearance node.
var _appearance: Node2D


func _ready() -> void:
	super._ready()

	# ── Build the appearance node ──────────────────────────────────────────
	var appearance_script := preload("res://scripts/npc/npc_appearance.gd")
	_appearance = Node2D.new()
	_appearance.set_script(appearance_script)
	_appearance.set("appearance_seed", hash(npc_id))
	add_child(_appearance)

	# Hide the static Sprite2D — appearance handles all drawing
	if has_node("Sprite2D"):
		$Sprite2D.visible = false

	# ── Destroyer: check if already broken ────────────────────────────────
	if npc_id == "proc_npc_destroyer" and SaveManager.get("destroyer_broken"):
		shatter()
		return

	# ── Placement registry ─────────────────────────────────────────────────
	var placement = PlacementRegistry.get_placement(npc_id)
	if placement.size() > 0:
		var raw_roles = placement.get("roles", [])
		roles.clear()
		for r in raw_roles:
			roles.append(str(r))
		presence_context = placement.get("context", "Overworld") as PresenceContext

	# ── Fallback dialogue ──────────────────────────────────────────────────
	if dialogue_lines.is_empty():
		dialogue_lines.append("Nice weather we're having in the decline.")

	# ── Role-specific appearance overrides ────────────────────────────────
	if roles.has("Cursed"):
		# Toxic green glow with a warping pulse animation
		_appearance.set("role_tint", Color(0.3, 1.0, 0.4))
		_appearance.queue_redraw()
		var tween := create_tween().set_loops()
		tween.tween_property(_appearance, "scale", Vector2(1.15, 0.88), 0.6)
		tween.tween_property(_appearance, "scale", Vector2(1.0, 1.0), 0.4)

	elif roles.has("Destroyer"):
		# Ominous red tint and slightly enlarged
		_appearance.set("role_tint", Color(1.0, 0.3, 0.2))
		_appearance.scale = Vector2(1.4, 1.4)
		_appearance.queue_redraw()

	elif roles.has("Shopkeeper"):
		# Warm golden merchant glow on outfit
		_appearance.set("role_tint", Color(1.0, 0.95, 0.6))
		_appearance.queue_redraw()

	# ── Generate shop inventory ────────────────────────────────────────────
	if roles.has("Shopkeeper"):
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(npc_id)
		_generate_shop_inventory(rng)


func _generate_shop_inventory(rng: RandomNumberGenerator) -> void:
	inventory.clear()

	var possible_items := [
		{"id": "DoubleJump", "name": "Double Jump Boots", "desc": "Allows a second jump in mid-air.", "price": 100},
		{"id": "VintageWineBottle", "name": "Vintage Wine", "desc": "A dusty bottle of pre-decline vintage.", "price": 30},
		{"id": "GoldenPocketWatch", "name": "Golden Pocket Watch", "desc": "Ticks backwards, but looks incredibly rich.", "price": 40},
		{"id": "OperaTicketStub", "name": "Opera Ticket", "desc": "A reminder of past luxury.", "price": 15},
		{"id": "FamilyPhotograph", "name": "Family Photograph", "desc": "Slightly faded, but filled with memories.", "price": 10},
		{"id": "SilverCigarCase", "name": "Silver Cigar Case", "desc": "Engraved with initials of a forgotten magnate.", "price": 25},
		{"id": "FlourBag", "name": "Bag of Flour", "desc": "High quality flour for baking.", "price": 20},
		{"id": "Crucifix", "name": "Tarnished Crucifix", "desc": "Provides heavy spiritual protection.", "price": 50}
	]

	# Select 2-4 random items
	var item_count := rng.randi_range(2, 4)
	for k in range(item_count):
		var item_data = possible_items[rng.randi() % possible_items.size()]
		# Prevent duplicates in the same shop
		var exists := false
		for entry in inventory:
			if entry.item_id == item_data["id"]:
				exists = true
				break
		if exists:
			continue

		var entry := ShopInventoryEntry.new()
		entry.item_id = item_data["id"]
		entry.display_name = item_data["name"]
		entry.description = item_data["desc"]
		entry.price = int(item_data["price"] * rng.randf_range(0.8, 1.2)) # price variance
		entry.currency = "coins"
		entry.stock = rng.randi_range(1, 3)
		entry.available = true
		entry.required_tier = "Stranger"
		inventory.append(entry)


func shatter() -> void:
	is_shattered = true
	if _appearance and _appearance.has_method("shatter"):
		_appearance.call("shatter")
	elif has_node("Sprite2D"):
		# Fallback if appearance node not yet created
		var spr: Sprite2D = $Sprite2D
		spr.modulate = Color(0.4, 0.4, 0.4)
		spr.scale = Vector2(1.0, 0.3)
	if has_node("SpeechBubble"):
		$SpeechBubble.visible = false
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	# Disable interaction
	if has_node("InteractionArea"):
		$InteractionArea.queue_free()
