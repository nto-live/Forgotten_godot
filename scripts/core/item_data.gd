class_name ItemData
extends Resource
## Data resource defining a single item in the game.

@export var id: String
@export var name: String
@export var description: String
@export var type: String  # "collectible", "upgrade", "quest_item", "speed_pickup"
@export var icon: Texture2D
@export var effect_type: String  # "luck_boost", "speed_boost", "hp_boost", etc.
@export var effect_value: float
@export var max_stack: int = 1
