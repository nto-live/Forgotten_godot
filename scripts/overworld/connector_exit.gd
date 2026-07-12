extends Area2D
## ConnectorExit — placed on overworld screens to trigger connector levels.
## When the player enters this area, loads a random connector level from the pool.

@export var from_region: String = ""
@export var to_region: String = ""


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	var level_path := ConnectorLevelPool.get_connector_level(from_region, to_region)
	if level_path == "":
		push_warning("ConnectorExit: No connector level found for '%s->%s'." % [from_region, to_region])
		return

	# Store pending region unlock so the level end trigger knows what to unlock.
	GameManager.set_meta("pending_region_unlock", to_region)
	GameManager.change_scene(level_path)
