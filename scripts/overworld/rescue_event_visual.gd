class_name RescueEventVisual
extends Node2D
## Visual representation of a Rescue Event on the overworld.
## Shows a bandit attacking an NPC with distress indicators and an interaction area.
## Spawned by RescueEventManager on screens with active rescue events.

@export var target_npc_id: String = ""
@export var bandit_count: int = 1
@export var screen_col: int = 0
@export var screen_row: int = 0

var _flash_timer: Timer
var _npc_sprite: Sprite2D
var _flash_white := false


func _ready() -> void:
	_create_bandit_sprite()
	_create_npc_sprite()
	_create_distress_indicator()
	_create_interaction_area()
	_start_flash_timer()


func _create_bandit_sprite() -> void:
	## Create a bandit sprite reusing OverworldPatrol visual style (red 8x8 with dark outline).
	var bandit := Sprite2D.new()
	bandit.name = "BanditSprite"

	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.8, 0.1, 0.1))
	# Darker outline for visibility (matches OverworldPatrol style)
	for x in range(8):
		img.set_pixel(x, 0, Color(0.4, 0.0, 0.0))
		img.set_pixel(x, 7, Color(0.4, 0.0, 0.0))
	for y in range(8):
		img.set_pixel(0, y, Color(0.4, 0.0, 0.0))
		img.set_pixel(7, y, Color(0.4, 0.0, 0.0))

	var tex := ImageTexture.create_from_image(img)
	bandit.texture = tex
	bandit.position = Vector2(12, 0)  # Adjacent to NPC
	bandit.z_index = 10
	add_child(bandit)

	# Attack animation: oscillate bandit toward NPC in a lunge loop
	_start_attack_animation(bandit)


func _start_attack_animation(bandit: Sprite2D) -> void:
	## Loop a lunge animation using a tween (bandit lunges toward NPC and back).
	var tween := create_tween()
	tween.set_loops()
	tween.tween_property(bandit, "position:x", 6.0, 0.3).set_ease(Tween.EASE_IN)
	tween.tween_property(bandit, "position:x", 12.0, 0.3).set_ease(Tween.EASE_OUT)


func _create_npc_sprite() -> void:
	## Create NPC placeholder sprite (blue 8x8) that will flash red/white.
	_npc_sprite = Sprite2D.new()
	_npc_sprite.name = "NPCSprite"

	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.4, 0.9))
	for x in range(8):
		img.set_pixel(x, 0, Color(0.1, 0.2, 0.5))
		img.set_pixel(x, 7, Color(0.1, 0.2, 0.5))
	for y in range(8):
		img.set_pixel(0, y, Color(0.1, 0.2, 0.5))
		img.set_pixel(7, y, Color(0.1, 0.2, 0.5))

	var tex := ImageTexture.create_from_image(img)
	_npc_sprite.texture = tex
	_npc_sprite.position = Vector2(-8, 0)  # NPC position (bandit is adjacent to the right)
	_npc_sprite.z_index = 10
	add_child(_npc_sprite)


func _start_flash_timer() -> void:
	## Flash NPC sprite red/white at 4Hz (toggle every 0.125s = 8 toggles/sec).
	_flash_timer = Timer.new()
	_flash_timer.name = "FlashTimer"
	_flash_timer.wait_time = 0.125  # 4Hz full cycle = 0.25s, half-period = 0.125s
	_flash_timer.autostart = true
	_flash_timer.timeout.connect(_on_flash_timeout)
	add_child(_flash_timer)


func _on_flash_timeout() -> void:
	_flash_white = not _flash_white
	if _npc_sprite:
		if _flash_white:
			_npc_sprite.modulate = Color(1.0, 1.0, 1.0)
		else:
			_npc_sprite.modulate = Color(1.0, 0.2, 0.2)


func _create_distress_indicator() -> void:
	## Red "!" floating above the scene to draw player attention.
	var label := Label.new()
	label.name = "DistressIndicator"
	label.text = "!"
	label.add_theme_color_override("font_color", Color(1.0, 0.0, 0.0))
	label.add_theme_font_size_override("font_size", 12)
	label.position = Vector2(-3, -20)
	label.z_index = 15
	add_child(label)


func _create_interaction_area() -> void:
	## Area2D with CircleShape2D (radius 24) for player engagement detection.
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1  # Detect player (layer 1)
	add_child(area)

	var col := CollisionShape2D.new()
	col.name = "CollisionShape"
	var shape := CircleShape2D.new()
	shape.radius = 24.0
	col.shape = shape
	area.add_child(col)

	area.body_entered.connect(_on_player_entered)


func _on_player_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_start_rescue_encounter()


func _start_rescue_encounter() -> void:
	## Notify RescueEventManager to start the rescue encounter for this event's screen.
	var manager := _get_rescue_event_manager()
	if manager:
		manager.start_rescue_encounter(screen_col, screen_row)


func _get_rescue_event_manager() -> Node:
	## Retrieve the RescueEventManager autoload from the scene tree.
	if has_node("/root/RescueEventManager"):
		return get_node("/root/RescueEventManager")
	return null
