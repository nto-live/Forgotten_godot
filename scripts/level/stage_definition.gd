class_name StageDefinition
extends Resource
## Defines a side-scrolling stage: theme, difficulty, enemies, hazards, and secrets.

@export var id: String = ""
@export var display_name: String = ""
@export var scene_path: String = ""
@export var theme: String = ""  # "city", "sewer", "cathedral", "rooftop", etc.
@export var difficulty_tier: int = 1  # 1-3
@export var is_connector: bool = false  # True for region connector levels
@export var connector_from: String = ""  # Region ID
@export var connector_to: String = ""  # Region ID
@export var has_boss: bool = false
@export var boss_id: String = ""
@export var secret_count: int = 0
@export var enemy_types: Array[String] = []
@export var hazard_types: Array[String] = []
