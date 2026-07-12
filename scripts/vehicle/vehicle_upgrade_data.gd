# scripts/vehicle/vehicle_upgrade_data.gd
# VehicleUpgradeData — Resource defining upgrade tiers for a vehicle stat.
class_name VehicleUpgradeData
extends Resource

## The stat this upgrade applies to: "speed", "armor", or "weapons".
@export var stat: String = ""

## Array of tier dictionaries. Each tier has: level (int), cost (int), value (float), description (String).
@export var tiers: Array[Dictionary] = []


## Returns the tier data for a given level, or null if not found.
func get_tier(level: int) -> Dictionary:
	for tier in tiers:
		if int(tier.get("level", -1)) == level:
			return tier
	return {}


## Returns the cost to upgrade to the given level.
func get_upgrade_cost(level: int) -> int:
	var tier := get_tier(level)
	return int(tier.get("cost", 0))


## Returns the stat value at the given level.
func get_value(level: int) -> float:
	var tier := get_tier(level)
	return float(tier.get("value", 1.0))


## Returns the max upgrade level available.
func get_max_level() -> int:
	var max_lvl := 0
	for tier in tiers:
		var lvl := int(tier.get("level", 0))
		if lvl > max_lvl:
			max_lvl = lvl
	return max_lvl
