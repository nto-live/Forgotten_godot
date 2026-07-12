class_name SingingAbility
extends Resource
## Resource definition for a singing-based combat ability.
## Each ability has damage, range, cooldown, visual/audio effects, and upgrade data.

@export var id: String = ""
@export var ability_name: String = ""
@export var description: String = ""
@export var damage: float = 1.0
@export var ability_range: float = 32.0
@export var cooldown: float = 1.0
@export var area_of_effect: float = 0.0
@export var visual_scene: PackedScene
@export var audio_clip: AudioStream
@export var unlock_cost: int = 0
@export var upgrade_costs: Array[int] = []
@export var damage_per_level: float = 1.0
@export var ability_type: String = "attack"  # "attack", "movement", "defensive"
