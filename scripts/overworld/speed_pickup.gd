extends Area2D
## A world-placed speed boost pickup that temporarily increases player speed.

@export var speed_multiplier: float = 1.5
@export var duration: float = 5.0

var _collected: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _on_body_entered(body: Node2D) -> void:
	if _collected:
		return
	if body.is_in_group("player"):
		_collect(body)


func _on_area_entered(area: Area2D) -> void:
	if _collected:
		return
	if area.is_in_group("player"):
		_collect(area)


func _collect(player_node: Node) -> void:
	_collected = true

	# Find SpeedController on the player or as a child
	var speed_ctrl: SpeedController = _find_speed_controller(player_node)
	if speed_ctrl:
		speed_ctrl.apply_speed_pickup(speed_multiplier, duration)

	# Audio feedback
	if has_node("/root/AudioManager"):
		AudioManager.play_sfx("coin")

	# Visual feedback — scale tween and fade out
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "scale", Vector2(1.5, 1.5), 0.2)
	tween.tween_property(self, "modulate:a", 0.0, 0.3)
	tween.chain().tween_callback(queue_free)


func _find_speed_controller(node: Node) -> SpeedController:
	# Check if the node itself is a SpeedController
	if node is SpeedController:
		return node as SpeedController
	# Check children
	for child in node.get_children():
		if child is SpeedController:
			return child as SpeedController
	# Check parent (in case area is a child of the player)
	var parent := node.get_parent()
	if parent:
		for child in parent.get_children():
			if child is SpeedController:
				return child as SpeedController
	return null
