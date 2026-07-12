class_name PlayerSideScroller
extends CharacterBody2D
## Zelda II-style side-scroller controller for Charlie.
## Handles movement, jumping, crouching, ladder climbing, and damage response.

signal hit_taken(damage: int)
signal died

@export var move_speed := 72.0
@export var acceleration := 12.0
@export var jump_force := 200.0
@export var climb_speed := 40.0
@export var knockback_force := 120.0
@export var invincibility_duration := 0.8
@export var flash_interval := 0.1
@export var gravity_scale := 1.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var ground_check: RayCast2D = $GroundCheck if has_node("GroundCheck") else null
@onready var ladder_check: Area2D = $LadderCheck if has_node("LadderCheck") else null
@onready var stats: PlayerStats = $PlayerStats
@onready var combat = $PlayerCombat if has_node("PlayerCombat") else null
@onready var hurtbox: Area2D = $Hurtbox if has_node("Hurtbox") else null

var speed_multiplier := 1.0
var is_crouching := false
var is_attacking := false
var is_climbing := false
var on_ladder := false
var is_knocked_back := false
var is_invincible := false
var is_dead := false
var facing_right := true
var is_backdashing := false
var backdash_cooldown_timer := 0.0
var jump_count := 0

const GRAVITY := 480.0


func _ready() -> void:
	stats.player_died.connect(_on_player_died)
	GameManager.player_stats = stats
	_setup_sprite()
	# Connect hurtbox for contact damage from enemies
	if hurtbox:
		hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	# Spawn recruited allies once the scene tree is ready
	_spawn_allies_deferred.call_deferred()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if GameManager.is_paused:
		return
	
	if backdash_cooldown_timer > 0:
		backdash_cooldown_timer -= delta
	
	if is_on_floor():
		jump_count = 0
	
	_handle_input()
	_apply_movement(delta)
	move_and_slide()
	_update_animations()


func _handle_input() -> void:
	# Ladder climbing
	on_ladder = ladder_check.has_overlapping_areas() if ladder_check else false
	if on_ladder and abs(Input.get_axis("move_up", "move_down")) > 0.3:
		is_climbing = true
	if is_climbing and not on_ladder:
		is_climbing = false
	if is_climbing and is_on_floor() and abs(Input.get_axis("move_left", "move_right")) > 0.5:
		is_climbing = false
	
	# Jump
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching and not is_climbing and not is_knocked_back:
		velocity.y = -jump_force
		jump_count = 1
	
	# Double jump
	if Input.is_action_just_pressed("jump") and not is_on_floor() and not is_climbing and not is_knocked_back and jump_count < 2 and stats.has_item("DoubleJump"):
		velocity.y = -jump_force
		jump_count = 2
	
	# Crouch
	is_crouching = Input.is_action_pressed("crouch") and is_on_floor() and not is_climbing
	
	# Backdash
	if Input.is_action_just_pressed("backdash") and is_on_floor() and not is_climbing and not is_knocked_back and not is_backdashing and not is_crouching and backdash_cooldown_timer <= 0:
		_start_backdash()
	
	# Combat inputs
	if not is_knocked_back and combat:
		if Input.is_action_just_pressed("attack_melee"):
			combat.attack_melee()
		if Input.is_action_just_pressed("attack_ranged"):
			# Ranged input now triggers equipped ability slot 2
			combat.use_equipped_ability(2)
		if Input.is_action_just_pressed("voice_sonic_cry"):
			combat.attack_voice_sonic_cry()
		if Input.is_action_just_pressed("voice_operatic_scream"):
			combat.attack_voice_operatic_scream()
	
	# Pause handled by PauseMenu autoload


func _apply_movement(delta: float) -> void:
	if is_knocked_back:
		# Apply gravity during knockback
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		return
	
	if is_backdashing:
		# Backdash overrides normal movement — horizontal only
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		return
	
	if is_climbing:
		velocity.y = Input.get_axis("move_up", "move_down") * climb_speed * speed_multiplier
		velocity.x = 0.0
		return
	
	# Gravity
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	
	# Horizontal movement
	var input_x := Input.get_axis("move_left", "move_right")
	var target_speed := 0.0
	
	# Use SpeedController if available for final speed calculation
	var speed_ctrl = get_node_or_null("SpeedController")
	var effective_speed := move_speed * speed_multiplier
	if speed_ctrl:
		effective_speed = speed_ctrl.get_final_speed() * speed_multiplier
	
	if not is_attacking:
		if is_crouching:
			target_speed = input_x * effective_speed * 0.3
		else:
			target_speed = input_x * effective_speed
	
	velocity.x = lerp(velocity.x, target_speed, acceleration * delta)
	
	# Flip sprite
	if input_x < -0.1:
		facing_right = false
		sprite.flip_h = true
	elif input_x > 0.1:
		facing_right = true
		sprite.flip_h = false


func _update_animations() -> void:
	if not anim_player:
		return
	if is_dead:
		return
	
	# Determine if running via SpeedController
	var speed_ctrl = get_node_or_null("SpeedController")
	var is_running_state = speed_ctrl.is_running if speed_ctrl else false
	
	if is_backdashing:
		anim_player.speed_scale = 1.0
		_play_anim("backdash")
	elif is_climbing:
		anim_player.speed_scale = 1.0
		_play_anim("climb")
	elif not is_on_floor():
		anim_player.speed_scale = 1.0
		_play_anim("jump")
	elif is_crouching:
		anim_player.speed_scale = 1.0
		_play_anim("crouch")
	elif abs(velocity.x) > 5.0:
		if is_running_state:
			# Try "run" animation, fallback to speed_scale on "walk"
			if anim_player.has_animation("run"):
				anim_player.speed_scale = 1.0
				_play_anim("run")
			else:
				anim_player.speed_scale = 1.5
				_play_anim("run")  # Will fallback in _play_anim if missing
		else:
			anim_player.speed_scale = 1.0
			_play_anim("run")  # Side-scroller uses "run" as default move anim
	else:
		anim_player.speed_scale = 1.0
		_play_anim("idle")


func _play_anim(anim_name: String) -> void:
	if anim_player.has_animation(anim_name):
		anim_player.play(anim_name)


func apply_hit(damage: int, knockback_dir: Vector2) -> void:
	if is_invincible or is_dead:
		return
	
	stats.take_damage(damage)
	hit_taken.emit(damage)
	RumbleManager.rumble_damage_taken()
	
	if stats.life <= 0:
		return
	
	# Knockback
	velocity = knockback_dir.normalized() * knockback_force
	_start_knockback()
	_start_invincibility()


func _start_knockback() -> void:
	is_knocked_back = true
	await get_tree().create_timer(0.25).timeout
	is_knocked_back = false


func _start_backdash() -> void:
	is_backdashing = true
	is_attacking = false
	backdash_cooldown_timer = GameConfig.BACKDASH_COOLDOWN
	RumbleManager.rumble_backdash()
	
	# Set velocity opposite to facing direction
	var dash_dir := -1.0 if facing_right else 1.0
	velocity.x = dash_dir * GameConfig.BACKDASH_SPEED
	velocity.y = -40.0  # Slight upward hop for visual flair
	
	# Brief invincibility at start
	is_invincible = true
	await get_tree().create_timer(GameConfig.BACKDASH_IFRAMES).timeout
	is_invincible = false
	
	# Wait for remaining dash duration
	var remaining := GameConfig.BACKDASH_DURATION - GameConfig.BACKDASH_IFRAMES
	if remaining > 0:
		await get_tree().create_timer(remaining).timeout
	
	is_backdashing = false
	velocity.x = 0.0


func _start_invincibility() -> void:
	is_invincible = true
	var elapsed := 0.0
	while elapsed < invincibility_duration:
		sprite.visible = not sprite.visible
		await get_tree().create_timer(flash_interval).timeout
		elapsed += flash_interval
	sprite.visible = true
	is_invincible = false


func _on_player_died() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	if anim_player and anim_player.has_animation("death"):
		anim_player.play("death")
	died.emit()


func set_attacking(attacking: bool) -> void:
	is_attacking = attacking


func set_speed_multiplier(multiplier: float) -> void:
	speed_multiplier = maxf(0.1, multiplier)


func _spawn_allies_deferred() -> void:
	## Ask GameManager to spawn any recruited allies near the player.
	## Called deferred so the scene tree is fully initialized first.
	if GameManager.has_method("spawn_recruited_allies"):
		GameManager.spawn_recruited_allies(self)


func _setup_sprite() -> void:
	## Load Charlie's side-scroller sprite from assets, or generate fallback.
	if sprite and sprite.texture != null:
		return
	if not sprite:
		return
	
	# Try loading from assets
	var tex_path := "res://Assets/Characters/charlie_sidescroller.png"
	if ResourceLoader.exists(tex_path):
		sprite.texture = load(tex_path) as Texture2D
		# Scale down to match collision box (~16x24 target from 128x192 source)
		var tex_size := sprite.texture.get_size()
		if tex_size.x > 32:
			var target_width := 16.0
			var scale_factor := target_width / tex_size.x
			sprite.scale = Vector2(scale_factor, scale_factor)
		return
	
	# Fallback: simple silhouette
	var img := Image.create(16, 24, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.1, 0.1, 0.15))
	sprite.texture = ImageTexture.create_from_image(img)


func _on_hurtbox_body_entered(body: Node2D) -> void:
	## Contact damage when an enemy body overlaps the player's hurtbox.
	if is_invincible or is_dead:
		return
	if body is EnemyBase and not body.is_dead and not body.is_stunned:
		var knockback_dir := (global_position - body.global_position).normalized()
		apply_hit(body.damage, knockback_dir * GameConfig.ENEMY_KNOCKBACK_FORCE)
