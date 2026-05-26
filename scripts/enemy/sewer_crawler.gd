class_name SewerCrawler
extends EnemyBase
## Low-profile ground crawler. Moves fast along the floor.
## Standing attacks miss due to low profile. Contact damage only.
## Cannot climb or jump.

const CRAWL_HEIGHT := 8.0  # Very low profile


func _ready() -> void:
	super._ready()
	health = 2
	damage = 1
	move_speed = 56.0  # 3.5 m/s equivalent
	xp_reward = GameConfig.SEWER_CRAWLER_XP
	cash_reward = GameConfig.SEWER_CRAWLER_CASH
	current_health = health
	attack_range = 12.0
	detection_range = 140.0
	attack_cooldown = 0.5
	self.modulate = Color(0.7, 0.9, 0.2)


func _ai_behavior(_delta: float) -> void:
	# Never jump — stay grounded
	if not is_on_floor():
		velocity.x = 0.0
		return

	var player := _find_player()
	if not player:
		velocity.x = 0.0
		return

	var dist := global_position.distance_to(player.global_position)
	var dir_to_player: float = sign(player.global_position.x - global_position.x)

	if dist <= detection_range:
		# Check if player is on a different vertical level (don't pursue up)
		var y_diff := player.global_position.y - global_position.y
		if y_diff < -32.0:
			# Player is above — can't reach, idle
			velocity.x = 0.0
			return

		if dist <= attack_range:
			# Contact damage
			velocity.x = dir_to_player * move_speed * 0.5
			_attack_player(player)
		else:
			# Chase along ground
			velocity.x = dir_to_player * move_speed
	else:
		# Patrol: move in current direction, reverse at edges
		if velocity.x == 0.0:
			velocity.x = move_speed  # Default patrol direction


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	# Low profile: attacks from above deal extra damage (stomping)
	if knockback.y > 0.0:
		damage_amount += 1
	# Ignore horizontal knockback (stays grounded)
	knockback.x *= 0.3
	knockback.y = 0.0
	super.take_damage(damage_amount, knockback)
