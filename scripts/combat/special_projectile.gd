extends Area2D
class_name SpecialProjectile

enum ProjectileType { DUAL_BULLET, FREEZE_RAY, IRON_HAMMER, CINDER_HAMMER }

var type = ProjectileType.DUAL_BULLET
var direction = Vector2.RIGHT
var speed = 250.0
var damage = 1
var lifetime = 2.0
var slow_duration = 2.0

# Hammer physics variables
var velocity = Vector2.ZERO
var gravity = 480.0
var rotate_speed = 10.0

func setup(p_type: ProjectileType, p_dir: Vector2, p_dmg: int, p_speed: float = 250.0) -> void:
	type = p_type
	direction = p_dir
	speed = p_speed
	damage = p_dmg
	
	collision_layer = 2
	collision_mask = 1 | 16 # Player and hazards/ground
	
	_create_visuals()
	
	if type == ProjectileType.IRON_HAMMER or type == ProjectileType.CINDER_HAMMER:
		# Give it an upward lobbed velocity
		velocity = direction * speed + Vector2(0, -200)
	else:
		velocity = direction * speed

func _create_visuals() -> void:
	var spr := Sprite2D.new()
	var w = 8
	var h = 8
	var color = Color.WHITE
	
	match type:
		ProjectileType.DUAL_BULLET:
			w = 6
			h = 4
			color = Color(1.0, 0.9, 0.4) # Bright yellow bullet
		ProjectileType.FREEZE_RAY:
			w = 10
			h = 6
			color = Color(0.4, 0.8, 1.0, 0.8) # Cryo beam color
		ProjectileType.IRON_HAMMER:
			w = 8
			h = 8
			color = Color(0.7, 0.7, 0.8) # Grey iron
		ProjectileType.CINDER_HAMMER:
			w = 12
			h = 10
			color = Color(0.4, 0.4, 0.4) # Dark grey cinder block
			
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	img.fill(color)
	
	# Draw details/borders
	for x in range(w):
		img.set_pixel(x, 0, Color(0,0,0,0.5))
		img.set_pixel(x, h - 1, Color(0,0,0,0.5))
	for y in range(h):
		img.set_pixel(0, y, Color(0,0,0,0.5))
		img.set_pixel(w - 1, y, Color(0,0,0,0.5))
		
	spr.texture = ImageTexture.create_from_image(img)
	add_child(spr)
	
	# Add collision shape
	var col := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = maxf(w, h) * 0.5
	col.shape = shape
	add_child(col)
	
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()
		return
		
	if type == ProjectileType.IRON_HAMMER or type == ProjectileType.CINDER_HAMMER:
		# Apply gravity to lobbed hammers
		velocity.y += gravity * delta
		global_position += velocity * delta
		rotation += rotate_speed * delta
	else:
		global_position += velocity * delta

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("apply_hit"):
		var kb_dir = velocity.normalized()
		if kb_dir == Vector2.ZERO:
			kb_dir = direction
		
		# Extra effects
		if type == ProjectileType.FREEZE_RAY:
			# Freeze / slow Charlie
			if body.has_method("set_stunned"):
				body.set_stunned(slow_duration)
			elif "move_speed" in body:
				body.move_speed *= 0.5
				get_tree().create_timer(slow_duration).timeout.connect(func():
					if is_instance_valid(body) and "move_speed" in body:
						body.move_speed *= 2.0
				)
		
		# Shake screen for cinder block slams / hits
		if type == ProjectileType.CINDER_HAMMER:
			var cam = get_tree().get_first_node_in_group("camera")
			if cam and cam.has_method("shake"):
				cam.shake(0.3, 10.0)
				
		body.apply_hit(damage, kb_dir * GameConfig.ENEMY_KNOCKBACK_FORCE * 6.0)
		queue_free()
	elif body.is_in_group("ground") or body.collision_layer & 16:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	var parent_node := area.get_parent()
	if parent_node and parent_node.has_method("take_damage"):
		parent_node.take_damage(damage)
		queue_free()
