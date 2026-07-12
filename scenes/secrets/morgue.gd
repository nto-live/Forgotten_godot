# scenes/secrets/morgue.gd
# Morgue — a hidden dark area found in the City region.
# Contains unique NPCs and lore items. Discovered via quest or luck.
extends Node2D

@export var location_id: String = "morgue"
@export var display_name: String = "Morgue"
@export var region: String = "city"


func _ready() -> void:
	# Placeholder: set up the interior layout.
	# NPCs and items will be added as child scenes.
	pass
