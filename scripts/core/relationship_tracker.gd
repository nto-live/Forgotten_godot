extends Node
## Tracks NPC relationship values for story branching and dialogue gating.
## Autoload — accessible globally as RelationshipTracker.

signal relationship_changed(npc_id: String, new_value: int, tier: String)

## Relationship tiers mapped by value range.
enum Tier { HOSTILE, COLD, NEUTRAL, FRIENDLY, TRUSTED, BONDED }

const TIER_NAMES := {
	Tier.HOSTILE: "Hostile",
	Tier.COLD: "Cold",
	Tier.NEUTRAL: "Neutral",
	Tier.FRIENDLY: "Friendly",
	Tier.TRUSTED: "Trusted",
	Tier.BONDED: "Bonded",
}

## Minimum relationship values required for each tier.
const FAVOR_THRESHOLD   := 1  ## Friendly — NPCs begin doing small favors.
const TRUSTED_THRESHOLD := 3  ## Trusted — NPCs offer bigger help and discounts.
const BONDED_THRESHOLD  := 5  ## Bonded — NPCs go out of their way for you.

## Dictionary of npc_id -> int relationship value.
var _relationships: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Returns the current relationship value for an NPC. Defaults to 0 (Neutral).
func get_relationship(npc_id: String) -> int:
	return _relationships.get(npc_id, 0)


## Changes the relationship value by the given amount. Emits relationship_changed.
func change_relationship(npc_id: String, amount: int) -> void:
	var current: int = _relationships.get(npc_id, 0)
	var new_value: int = current + amount
	_relationships[npc_id] = new_value
	relationship_changed.emit(npc_id, new_value, get_tier(npc_id))

	# Check for sabbatical milestone when reaching Bonded tier
	if new_value >= 5 and current < 5:
		_register_bonded_milestone(npc_id)


## Sets the relationship to an exact value.
func set_relationship(npc_id: String, value: int) -> void:
	var old_value: int = _relationships.get(npc_id, 0)
	_relationships[npc_id] = value
	relationship_changed.emit(npc_id, value, get_tier(npc_id))

	if value >= 5 and old_value < 5:
		_register_bonded_milestone(npc_id)


## Returns the tier name string for the given NPC.
func get_tier(npc_id: String) -> String:
	var value: int = get_relationship(npc_id)
	return TIER_NAMES[_get_tier_enum(value)]


## Returns the tier enum value based on relationship integer.
func _get_tier_enum(value: int) -> Tier:
	if value <= -3:
		return Tier.HOSTILE
	elif value <= -1:
		return Tier.COLD
	elif value == 0:
		return Tier.NEUTRAL
	elif value <= 2:
		return Tier.FRIENDLY
	elif value <= 4:
		return Tier.TRUSTED
	else:
		return Tier.BONDED


## Registers a sabbatical milestone when an NPC reaches Bonded tier.
func _register_bonded_milestone(npc_id: String) -> void:
	var sabbatical := get_tree().get_first_node_in_group("sabbatical")
	if sabbatical and sabbatical.has_method("register_npc_interaction"):
		sabbatical.register_npc_interaction("%s_Bonded" % npc_id.capitalize())


## Returns all relationship data for saving.
func get_save_data() -> Dictionary:
	return _relationships.duplicate()


## Loads relationship data from a save.
func load_save_data(data: Dictionary) -> void:
	_relationships = data.duplicate()


# ---------------------------------------------------------------------------
# Convenience tier helpers
# ---------------------------------------------------------------------------

## Returns true if the NPC is at least Friendly (value >= FAVOR_THRESHOLD).
func is_at_least_friendly(npc_id: String) -> bool:
	return get_relationship(npc_id) >= FAVOR_THRESHOLD


## Returns true if the NPC is at least Trusted (value >= TRUSTED_THRESHOLD).
func is_at_least_trusted(npc_id: String) -> bool:
	return get_relationship(npc_id) >= TRUSTED_THRESHOLD


## Returns true if the NPC is at least Bonded (value >= BONDED_THRESHOLD).
func is_at_least_bonded(npc_id: String) -> bool:
	return get_relationship(npc_id) >= BONDED_THRESHOLD
