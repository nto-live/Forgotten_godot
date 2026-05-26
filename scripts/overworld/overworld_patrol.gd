class_name OverworldPatrol
extends CharacterBody2D
## Patrol enemy on the overworld. Player can stop and fight them.

@export var patrol_speed := 32.0
@export var patrol_distance := 64.0

var start_position: Vector2
var moving_right := true
var player_nearby := false


func _ready() -> void:
	start_position = global_position
	add_to_group("overworld_enemies")
	_create_interaction_area()


func _physics_process(_delta: float) -> void:
	if moving_right:
		velocity.x = patrol_speed
		if global_position.x > start_position.x + patrol_distance:
			moving_right = false
	else:
		velocity.x = -patrol_speed
		if global_position.x < start_position.x - patrol_distance:
			moving_right = true
	
	velocity.y = 0
	move_and_slide()


func _create_interaction_area() -> void:
	## Create an Area2D so the player can interact with this bandit.
	var area := Area2D.new()
	area.name = "InteractionArea"
	area.collision_layer = 0
	area.collision_mask = 1  # Detect player
	add_child(area)
	
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 20.0
	col.shape = shape
	area.add_child(col)
	
	area.body_entered.connect(_on_player_entered)
	area.body_exited.connect(_on_player_exited)


func _on_player_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = true
		body.set_meta("nearby_bandit", self)
		_show_fight_prompt(true)


func _on_player_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_nearby = false
		if body.has_meta("nearby_bandit") and body.get_meta("nearby_bandit") == self:
			body.remove_meta("nearby_bandit")
		_show_fight_prompt(false)


func _show_fight_prompt(show: bool) -> void:
	var existing := get_node_or_null("FightPrompt")
	if show and not existing:
		var label := Label.new()
		label.name = "FightPrompt"
		label.text = "[E] Fight"
		label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.2))
		label.add_theme_font_size_override("font_size", 7)
		label.position = Vector2(-14, -22)
		label.z_index = 15
		add_child(label)
	elif not show and existing:
		existing.queue_free()
