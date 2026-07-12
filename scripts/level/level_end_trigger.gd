extends Area2D
## LevelEndTrigger — placed at the end of connector levels.
## On player contact: unlocks the target region and transitions to it.

@export var unlock_region: String = ""
@export var target_region: String = ""


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	# Determine which region to unlock — prefer export, fallback to GameManager meta.
	var region_to_unlock := unlock_region
	if region_to_unlock == "" and GameManager.has_meta("pending_region_unlock"):
		region_to_unlock = GameManager.get_meta("pending_region_unlock")

	var region_to_enter := target_region
	if region_to_enter == "":
		region_to_enter = region_to_unlock

	if region_to_unlock != "":
		OverworldRegionManager.unlock_region(region_to_unlock)

	# Authorize and enter the target region.
	OverworldRegionManager.authorize_transition()
	OverworldRegionManager.enter_region(region_to_enter, "entrance")

	# Clean up meta.
	if GameManager.has_meta("pending_region_unlock"):
		GameManager.remove_meta("pending_region_unlock")
