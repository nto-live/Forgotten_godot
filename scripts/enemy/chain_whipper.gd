class_name ChainWhipper
extends EnemyBase
## Melee enemy with a wide-arc chain whip attack.
## Walks toward the player, winds up, then lashes out hitting everything in a
## 64px horizontal arc on both sides. Deals heavy damage with strong knockback.

enum State { PURSUING, WINDING_UP, ATTACKING, COOLDOWN }

const WINDUP_DURATION := 0.4
const ATTACK_DURATION := 0.2
const COOLDOWN_DURATION := 1.0
const WHIP_RANGE := 64.0
const WHIP_KNOCKBACK_MULTIPLIER := 16.0

var state := State.PURSUING
var state_timer := 0.0
var _whip_line: Line2D = null
var _whip_sweep_progress := 0.0
var _has_dealt_damage := false


func _ready() -> void:
	super._ready()
	health = 4
	damage = 2
	move_speed = 35.0
	detection_range = 140.0
	attack_range = 48.0
	xp_reward = GameConfig.CHAIN_WHIPPER_XP
	cash_reward = GameConfig.CHAIN_WHIPPER_CASH
	current_health = health
	attack_cooldown = WINDUP_DURATION + ATTACK_DURATION + COOLDOWN_DURATION
	self.modulate = Color(0.4, 0.4, 0.45)


func _ai_behavior(delta: float) -> void:
	match state:
		State.PURSUING:
			var player := _find_player()
			if player:
				var dist := global_position.distance_to(player.global_position)
				if dist <= attack_range:
					_start_windup()
				elif dist <= detection_range:
					var dir: float = sign(player.global_position.x - global_position.x)
					velocity.x = dir * move_speed
				else:
					_idle_patrol(delta)
			else:
				_idle_patrol(delta)

		State.WINDING_UP:
			velocity.x = 0.0
			state_timer -= delta
			# Visual: shake slightly during windup
			if sprite:
				sprite.offset.x = randf_range(-1.0, 1.0)
			if state_timer <= 0.0:
				if sprite:
					sprite.offset.x = 0.0
				_start_attack()

		State.ATTACKING:
			velocity.x = 0.0
			state_timer -= delta
			_whip_sweep_progress = 1.0 - (state_timer / ATTACK_DURATION)
			_update_whip_visual()
			if not _has_dealt_damage and _whip_sweep_progress >= 0.5:
				_deal_whip_damage()
				_has_dealt_damage = true
			if state_timer <= 0.0:
				_end_attack()

		State.COOLDOWN:
			velocity.x = 0.0
			state_timer -= delta
			if state_timer <= 0.0:
				state = State.PURSUING


func _start_windup() -> void:
	state = State.WINDING_UP
	state_timer = WINDUP_DURATION


func _start_attack() -> void:
	state = State.ATTACKING
	state_timer = ATTACK_DURATION
	_whip_sweep_progress = 0.0
	_has_dealt_damage = false
	_create_whip_visual()
	AudioManager.play_sfx("hit")


func _end_attack() -> void:
	state = State.COOLDOWN
	state_timer = COOLDOWN_DURATION
	_remove_whip_visual()


func _create_whip_visual() -> void:
	## Create a Line2D to represent the chain whip sweep.
	_whip_line = Line2D.new()
	_whip_line.width = 2.0
	_whip_line.default_color = Color(0.6, 0.6, 0.65)
	_whip_line.z_index = 15
	add_child(_whip_line)


func _update_whip_visual() -> void:
	## Animate the whip sweeping from one side to the other.
	if not _whip_line:
		return
	_whip_line.clear_points()

	# Sweep from -PI to PI (full horizontal arc)
	var sweep_angle := lerpf(-PI, PI, _whip_sweep_progress)
	var segments := 6
	var chain_length := WHIP_RANGE

	_whip_line.add_point(Vector2.ZERO)
	for i in range(1, segments + 1):
		var t := float(i) / float(segments)
		var seg_angle := lerpf(0.0, sweep_angle, t)
		var seg_length := chain_length * t
		var point := Vector2(cos(seg_angle) * seg_length, sin(seg_angle) * seg_length * 0.3)
		_whip_line.add_point(point)


func _remove_whip_visual() -> void:
	if _whip_line:
		_whip_line.queue_free()
		_whip_line = null


func _deal_whip_damage() -> void:
	## Damage everything within WHIP_RANGE on both sides (player and rescue NPCs).
	# Check player
	var player := _find_player()
	if player:
		var dist := absf(player.global_position.x - global_position.x)
		var y_dist := absf(player.global_position.y - global_position.y)
		if dist <= WHIP_RANGE and y_dist <= 32.0:
			var kb_dir := sign(player.global_position.x - global_position.x)
			if kb_dir == 0.0:
				kb_dir = 1.0
			var knockback := Vector2(kb_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * WHIP_KNOCKBACK_MULTIPLIER, -40.0)
			player.apply_hit(damage, knockback)

	# Check rescue NPCs
	var npcs := get_tree().get_nodes_in_group("rescue_npc")
	for npc in npcs:
		if not is_instance_valid(npc):
			continue
		var npc_node := npc as Node2D
		if not npc_node:
			continue
		var dist := absf(npc_node.global_position.x - global_position.x)
		var y_dist := absf(npc_node.global_position.y - global_position.y)
		if dist <= WHIP_RANGE and y_dist <= 32.0:
			if npc_node.has_method("take_damage"):
				npc_node.take_damage(damage)
