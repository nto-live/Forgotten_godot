class_name EnemyAttack
extends Resource
## Defines a single attack that an enemy can perform.

@export var attack_name: String = ""
@export var damage: int = 1
@export var attack_range: float = 24.0
@export var projectile_scene: PackedScene
@export var animation_name: String = ""
