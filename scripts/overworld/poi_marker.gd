# scripts/overworld/poi_marker.gd
# POIMarker — a point-of-interest marker placed on overworld screens.
# Represents towns, landmarks, and other notable locations visible on the map.
extends Area2D

## The display name of this point of interest.
@export var location_name: String = ""

## Type of POI: "town", "landmark", "shop", "quest"
@export var poi_type: String = "landmark"

## Which region this POI belongs to.
@export var region: String = ""

## Optional scene to load when the player enters this POI (for towns).
@export var interior_scene: PackedScene = null

## Whether the player can enter/interact with this POI.
@export var is_enterable: bool = false

## Visual label shown above the marker.
var _label: Label = null


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_create_label()


## Called when a physics body enters this area.
func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return

	if is_enterable and interior_scene:
		_enter_poi()


## Transitions to the POI interior scene.
func _enter_poi() -> void:
	if interior_scene == null:
		return
	get_tree().change_scene_to_packed(interior_scene)


## Creates a floating label above the marker for identification.
func _create_label() -> void:
	_label = Label.new()
	_label.text = location_name
	_label.add_theme_font_size_override("font_size", 8)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.position = Vector2(-30, -20)
	add_child(_label)


## Returns POI data as a dictionary (for map/UI display).
func get_poi_data() -> Dictionary:
	return {
		"name": location_name,
		"type": poi_type,
		"region": region,
		"position": global_position,
		"enterable": is_enterable,
	}
