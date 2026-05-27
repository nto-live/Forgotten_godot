# scripts/bosses/final_maestro.gd
extends "res://scripts/enemy/boss_enemy.gd"
class_name FinalMaestro

signal final_maestro_defeated

@export var crystal_scene: PackedScene
@export var sonic_wave_scene: PackedScene

var active_crystals: Array = []
var attack_cooldown: float = 0.0
var tele_cooldown: float = 0.0

func _ready() -> void:
	boss_name = "Final Maestro"
	total_phases = 3
	phase_health = [50, 50, 50]
	detection_range = 500.0
	attack_range = 250.0
	move_speed = 60.0
	damage = 8
	super._ready()
	self.modulate = Color(0.9, 0.1, 0.1) # Sleek crimson palette
	
	# Spawn 3 resonance crystals around the arena for Phase 1
	call_deferred("_spawn_resonance_crystals")


func _process(delta: float) -> void:
	super._process(delta)
	if attack_cooldown > 0.0:
		attack_cooldown -= delta
	if tele_cooldown > 0.0:
		tele_cooldown -= delta


func _spawn_resonance_crystals() -> void:
	# Spawn 3 resonance crystals procedurally
	var parent := get_parent()
	if not parent:
		return
	
	var offsets := [Vector2(-120, -40), Vector2(0, -90), Vector2(120, -40)]
	for i in range(3):
		var crystal := StaticBody2D.new()
		crystal.name = "ResonanceCrystal_%d" % i
		crystal.position = global_position + offsets[i]
		crystal.collision_layer = 4 # Solid ground/destructible
		crystal.collision_mask = 1
		
		# Give it HP metadata so player can hit it
		crystal.set_meta("health", 15)
		crystal.set_meta("is_crystal", true)
		
		var col := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(24, 40)
		col.shape = shape
		crystal.add_child(col)
		
		var sprite := ColorRect.new()
		sprite.size = Vector2(24, 40)
		sprite.position = Vector2(-12, -20)
		sprite.color = Color(0.2, 0.8, 1.0, 0.8) # cyan resonance
		crystal.add_child(sprite)
		
		parent.add_child(crystal)
		active_crystals.append(crystal)


func take_damage(damage_amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	# Check Phase 1 invulnerability
	if current_phase == 0:
		_clean_dead_crystals()
		if active_crystals.size() > 0:
			# Impenetrable sonic shield triggers dialogue
			var dialogue_ui = get_node_or_null("/root/DialogueUI")
			if dialogue_ui and dialogue_ui.has_method("show_message"):
				dialogue_ui.show_message("Maestro: 'Foolish Charlie! You cannot pierce my Sonic Shield while my resonance crystals hum!'")
			return
	
	super.take_damage(damage_amount, knockback)


func _on_phase_change(new_phase: int) -> void:
	super._on_phase_change(new_phase)
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		if new_phase == 1:
			dialogue_ui.show_message("Maestro: 'The shield lies broken... but can you withstand my MELEE CRESCENDO?!'")
		elif new_phase == 2:
			dialogue_ui.show_message("Maestro: 'Hear the final movement! My DOOMSDAY SYMPHONY!'")


func _phase_one_behavior(player: Node2D) -> void:
	# Hover in place behind shield, occasionally fire arcing sonic pulses
	_clean_dead_crystals()
	if attack_cooldown <= 0.0:
		_fire_sonic_pulse(player.global_position)
		attack_cooldown = 2.5


func _phase_two_behavior(player: Node2D) -> void:
	# Teleport behind player and execute rapid slashes
	var dist := global_position.distance_to(player.global_position)
	if tele_cooldown <= 0.0 and dist > 100.0:
		_teleport_behind_player(player)
		tele_cooldown = 4.0
		attack_cooldown = 0.5
	
	if attack_cooldown <= 0.0:
		_melee_slash(player)
		attack_cooldown = 1.2


func _phase_three_behavior(player: Node2D) -> void:
	# Enraged Bullet Hell doomsday symphony
	if attack_cooldown <= 0.0:
		_fire_bullet_hell_wave()
		attack_cooldown = 1.5


func _clean_dead_crystals() -> void:
	active_crystals = active_crystals.filter(func(c): return is_instance_valid(c) and c.get_meta("health", 0) > 0)


func _fire_sonic_pulse(target_pos: Vector2) -> void:
	# Arcing projectile fallback logic
	var parent := get_parent()
	if not parent:
		return
	var dir := (target_pos - global_position).normalized()
	# Fallback projectile: simple kinematic sprite
	var proj := CharacterBody2D.new()
	proj.position = global_position
	proj.collision_layer = 0
	proj.collision_mask = 1 # hits player
	
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 8.0
	col.shape = shape
	proj.add_child(col)
	
	var rect := ColorRect.new()
	rect.size = Vector2(16, 16)
	rect.position = Vector2(-8, -8)
	rect.color = Color.CYAN
	proj.add_child(rect)
	
	proj.velocity = dir * 150.0
	parent.add_child(proj)
	
	# Connect hit
	proj.set_script(load("res://scripts/weapons/projectile.gd") if ResourceLoader.exists("res://scripts/weapons/projectile.gd") else null)


func _teleport_behind_player(player: Node2D) -> void:
	var tele_offset := Vector2(-48 if player.velocity.x >= 0 else 48, -16)
	global_position = player.global_position + tele_offset
	# Flash effect
	modulate.a = 0.2
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 0.3)


func _melee_slash(player: Node2D) -> void:
	var dist := global_position.distance_to(player.global_position)
	if dist <= 64.0 and player.has_method("apply_hit"):
		var knock_dir := (player.global_position - global_position).normalized()
		player.apply_hit(damage, knock_dir * 180.0)


func _fire_bullet_hell_wave() -> void:
	# Shoot overlapping arcing projectile volleys (8 directions)
	var parent := get_parent()
	if not parent:
		return
	
	var num_bullets := 8
	for i in range(num_bullets):
		var angle := (TAU / num_bullets) * i
		var dir := Vector2.from_angle(angle)
		
		var bullet := CharacterBody2D.new()
		bullet.position = global_position
		bullet.collision_layer = 0
		bullet.collision_mask = 1
		
		var col := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 6.0
		col.shape = shape
		bullet.add_child(col)
		
		var rect := ColorRect.new()
		rect.size = Vector2(12, 12)
		rect.position = Vector2(-6, -6)
		rect.color = Color(1.0, 0.0, 0.2) # crimson bullet hell
		bullet.add_child(rect)
		
		bullet.velocity = dir * 180.0
		parent.add_child(bullet)


func _on_defeated() -> void:
	final_maestro_defeated.emit()
	# Clean up remaining crystals
	for c in active_crystals:
		if is_instance_valid(c):
			c.queue_free()
	active_crystals.clear()
	
	# Defeated! Trigger Ending
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("trigger_kill_ending"):
		game_mgr.call_deferred("trigger_kill_ending")
