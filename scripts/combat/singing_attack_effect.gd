class_name SingingAttackEffect
extends Area2D
## Base class for singing attack visual/audio effects.
## Spawns visuals, plays audio, detects enemies in hitbox, applies damage, then cleans up.

@export var effect_duration := 0.3
@export var knockback_force := 64.0

var ability: SingingAbility
var damage_amount: float = 1.0
var source_position := Vector2.ZERO
var has_hit: Array[Node2D] = []

@onready var _lifetime := effect_duration
@onready var _audio_player: AudioStreamPlayer2D = null
@onready var _visual_instance: Node2D = null


func _ready() -> void:
	# Set collision to detect enemies
	collision_layer = 0
	collision_mask = 2  # Enemy layer
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	_spawn_visual()
	_play_audio()


func _process(delta: float) -> void:
	_lifetime -= delta
	if _lifetime <= 0.0:
		queue_free()


func setup(singing_ability: SingingAbility, dmg: float, src_pos: Vector2) -> void:
	## Call before adding to tree to configure the effect.
	ability = singing_ability
	damage_amount = dmg
	source_position = src_pos
	if ability:
		effect_duration = maxf(0.1, ability.cooldown * 0.3)


func _spawn_visual() -> void:
	if ability and ability.visual_scene:
		_visual_instance = ability.visual_scene.instantiate() as Node2D
		add_child(_visual_instance)
	else:
		# Default visual: colored expanding ring
		_create_default_visual()


func _create_default_visual() -> void:
	var sprite := Sprite2D.new()
	var size := 16
	if ability:
		size = int(ability.area_of_effect) if ability.area_of_effect > 0 else 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.6, 0.8, 1.0, 0.7))
	sprite.texture = ImageTexture.create_from_image(img)
	sprite.z_index = 10
	add_child(sprite)
	_visual_instance = sprite
	# Fade out
	var tween := create_tween()
	tween.tween_property(sprite, "modulate:a", 0.0, effect_duration)


func _play_audio() -> void:
	if ability and ability.audio_clip:
		_audio_player = AudioStreamPlayer2D.new()
		_audio_player.stream = ability.audio_clip
		_audio_player.bus = "SFX" if AudioServer.get_bus_index("SFX") >= 0 else "Master"
		add_child(_audio_player)
		_audio_player.play()
	else:
		AudioManager.play_sfx("attack")


func _on_body_entered(body: Node2D) -> void:
	if body in has_hit:
		return
	if body is EnemyBase:
		has_hit.append(body)
		_apply_damage(body)


func _on_area_entered(area: Area2D) -> void:
	var parent := area.get_parent()
	if parent and parent is EnemyBase and parent not in has_hit:
		has_hit.append(parent)
		_apply_damage(parent)


func _apply_damage(enemy: EnemyBase) -> void:
	var knockback_dir := (enemy.global_position - global_position).normalized()
	
	var is_killing_blow: bool = enemy.current_health <= int(damage_amount)
	var should_apply_feedback := is_killing_blow
			
	enemy.take_damage(int(damage_amount), knockback_dir * knockback_force)
	
	if should_apply_feedback:
		# Trigger hit feedback
		var hit_fb = get_node_or_null("/root/HitFeedback")
		if hit_fb and hit_fb.has_method("do_hit_feedback"):
			hit_fb.do_hit_feedback(enemy.global_position, damage_amount / 5.0)
