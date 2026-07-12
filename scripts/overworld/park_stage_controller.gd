class_name ParkStageController
extends Node2D
## Controls the visual appearance of the Park based on restoration stage.
## Swaps tilemap layer visibility to reflect the current stage.
##
## Expected tilemap layer names:
## - "Base" (always visible — neglected state)
## - "Cleanup" (stage 1+ — removes litter, adds patches)
## - "Restoration" (stage 2+ — flowers, lights)
## - "Thriving" (stage 3 — full decorations, effects)

@export var tilemap: TileMapLayer = null

# Layer node references (child nodes toggled by stage)
@export var cleanup_layer: CanvasItem = null
@export var restoration_layer: CanvasItem = null
@export var thriving_layer: CanvasItem = null


func _ready() -> void:
	ParkRestorationManager.stage_changed.connect(_on_stage_changed)
	_apply_stage(ParkRestorationManager.get_stage())


func _on_stage_changed(new_stage: int) -> void:
	_apply_stage(new_stage)


## Sets layer visibility based on the current restoration stage.
func _apply_stage(stage: int) -> void:
	# Stage 0: only base layer visible (neglected)
	if cleanup_layer:
		cleanup_layer.visible = stage >= 1
	if restoration_layer:
		restoration_layer.visible = stage >= 2
	if thriving_layer:
		thriving_layer.visible = stage >= 3
