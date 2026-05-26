# scripts/encounters/rescue_encounter_npc.gd
# Damageable NPC entity placed in rescue encounter scenes.
# Takes damage from both player projectiles (layer 2) and enemy projectiles (layer 4).
# Health scales by difficulty. Emits npc_killed when health reaches zero.
class_name RescueEncounterNPC
extends CharacterBody2D

signal npc_killed
signal npc_hit(remaining_health: int)

## Maximum health for this NPC (overridden by difficulty scaling in setup or _ready).
@export var max_health: int = 4

## The NPC identifier from placement.json, set via setup().
var npc_id: String = ""
var current_health: int
var difficulty: String = "medium"

var _health_bar: ProgressBar
var _sprite: Sprite2D
var _hitbox: Area2D


func _ready() -> void:
	add_to_group("rescue_npc")
	_set_health_from_difficulty()
	current_health = max_health
	_create_collision_shape()
	_create_sprite()
	_create_health_bar()
	_create_hitbox()


## Configure this NPC for a rescue encounter.
## Call after instantiation to set the NPC identity and difficulty-scaled health.
func setup(p_npc_id: String, p_difficulty: String) -> void:
	npc_id = p_npc_id
	difficulty = p_difficulty
	_set_health_from_difficulty()
	current_health = max_health
	if _health_bar:
		_health_bar.max_value = max_health
		_health_bar.value = max_health
	_update_health_bar()


func _set_health_from_difficulty() -> void:
	match difficulty:
		"easy":
			max_health = 3
		"medium":
			max_health = 4
		"hard":
			max_health = 5
		"very_hard":
			max_health = 6
		_:
			max_health = 4


func _create_collision_shape() -> void:
	# Skip if a CollisionShape2D already exists from the scene tree
	if get_node_or_null("CollisionShape2D"):
		return
	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 16)
	col_shape.shape = shape
	col_shape.position = Vector2(0, -8)
	add_child(col_shape)


func _create_sprite() -> void:
	_sprite = Sprite2D.new()
	_sprite.name = "Sprite2D"
	_sprite.position = Vector2(0, -8)
	# Placeholder NPC: 12x16 blue rectangle
	var img := Image.create(12, 16, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.4, 0.9))
	_sprite.texture = ImageTexture.create_from_image(img)
	add_child(_sprite)


func _create_health_bar() -> void:
	_health_bar = ProgressBar.new()
	_health_bar.name = "HealthBar"
	_health_bar.min_value = 0
	_health_bar.max_value = max_health
	_health_bar.value = max_health
	_health_bar.show_percentage = false
	_health_bar.size = Vector2(32, 4)
	_health_bar.position = Vector2(-16, -20)
	_update_health_bar_color()
	add_child(_health_bar)


func _create_hitbox() -> void:
	_hitbox = Area2D.new()
	_hitbox.name = "Hitbox"
	# Hitbox on layer 5 (bit 4 = value 16)
	_hitbox.collision_layer = 16
	# Mask layers 2 and 4 (bits 1 + 3 = values 2 + 8 = 10)
	_hitbox.collision_mask = 10

	var col_shape := CollisionShape2D.new()
	col_shape.name = "CollisionShape2D"
	var shape := RectangleShape2D.new()
	shape.size = Vector2(12, 16)
	col_shape.shape = shape
	col_shape.position = Vector2(0, -8)
	_hitbox.add_child(col_shape)

	_hitbox.area_entered.connect(_on_hitbox_area_entered)
	add_child(_hitbox)


func _on_hitbox_area_entered(_area: Area2D) -> void:
	take_damage(1)


func take_damage(amount: int) -> void:
	if current_health <= 0:
		return

	current_health -= amount
	if current_health < 0:
		current_health = 0

	_update_health_bar()
	npc_hit.emit(current_health)

	if current_health <= 0:
		npc_killed.emit()


func _update_health_bar() -> void:
	if _health_bar:
		_health_bar.value = current_health
		_update_health_bar_color()


func _update_health_bar_color() -> void:
	if not _health_bar:
		return

	var health_percent := 0.0
	if max_health > 0:
		health_percent = float(current_health) / float(max_health) * 100.0

	var style := StyleBoxFlat.new()
	if health_percent > 66.0:
		style.bg_color = Color(0.2, 0.8, 0.2)  # Green
	elif health_percent > 33.0:
		style.bg_color = Color(0.9, 0.8, 0.1)  # Yellow
	else:
		style.bg_color = Color(0.9, 0.2, 0.2)  # Red

	_health_bar.add_theme_stylebox_override("fill", style)
