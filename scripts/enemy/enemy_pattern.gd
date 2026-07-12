class_name EnemyPattern
extends Resource
## Defines an enemy's attack pattern: which attacks it uses, timing, and behavior.

@export var pattern_name: String = ""
@export var attacks: Array[EnemyAttack] = []
@export var telegraph_duration: float = 0.5
@export var cooldown_between_attacks: float = 1.0
@export var movement_type: String = "chase"  # "chase", "patrol", "strafe", "stationary"
@export var aggro_range: float = 120.0
