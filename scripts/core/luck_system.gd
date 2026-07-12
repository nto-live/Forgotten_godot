class_name LuckSystem
extends RefCounted
## Static utility functions for luck-based rolls.

## Returns a quality tier from 0 (common) to 3 (legendary).
## Higher luck increases the chance of higher tiers.
static func roll_loot_quality(base_luck: int) -> int:
	var roll := randf()
	# Luck shifts thresholds — each point of luck adds ~2% chance for better tiers
	var luck_bonus := clampf(base_luck * 0.02, 0.0, 0.5)

	if roll < 0.05 + luck_bonus * 0.5:
		return 3  # Legendary
	elif roll < 0.15 + luck_bonus:
		return 2  # Rare
	elif roll < 0.40 + luck_bonus:
		return 1  # Uncommon
	else:
		return 0  # Common


## Returns true if a secret area is discovered. Probability scales with luck.
## Base chance is 10%, each luck point adds ~3%.
static func roll_secret_discovery(base_luck: int) -> bool:
	var chance := clampf(0.10 + base_luck * 0.03, 0.0, 0.9)
	return randf() < chance


## Returns a relationship gain multiplier between 1.0 and 2.0.
## Each luck point adds 0.05 to the multiplier.
static func get_relationship_bonus(base_luck: int) -> float:
	return clampf(1.0 + base_luck * 0.05, 1.0, 2.0)
