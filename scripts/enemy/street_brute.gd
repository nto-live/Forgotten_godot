class_name StreetBrute
extends EnemyBase
## Melee-focused enemy. Charges at the player and punches.

@export var charge_speed := 64.0

func _ready() -> void:
	super._ready()
	health = 3
	damage = 1
	xp_reward = GameConfig.STREET_BRUTE_XP
	cash_reward = GameConfig.STREET_BRUTE_CASH
	current_health = health
	self.modulate = Color(1.0, 0.4, 0.4)


func _ai_behavior(delta: float) -> void:
	var player := _find_player()
	if not player:
		_idle_patrol(delta)
		return
	
	var dist := global_position.distance_to(player.global_position)
	if dist <= attack_range:
		velocity.x = 0.0
		_attack_player(player)
	elif dist <= detection_range:
		var dir: float = sign(player.global_position.x - global_position.x)
		velocity.x = dir * charge_speed
	else:
		_idle_patrol(delta)
