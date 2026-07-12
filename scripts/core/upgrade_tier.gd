class_name UpgradeTier
extends Resource
## Data resource defining a single upgrade tier with cost and stat effect.

@export var tier: int
@export var cost_red_orbs: int
@export var stat_name: String  # "walk_speed", "vehicle_speed", "vehicle_armor"
@export var value: float
@export var description: String
