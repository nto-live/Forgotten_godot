# scripts/overworld/connector_visuals.gd
# ConnectorVisuals — placeholder script documenting the visual requirements
# for connector tiles between overworld regions. This is primarily an art/asset
# task; this script provides the data structure for theme transitions.
#
# VISUAL REQUIREMENTS:
# -------------------
# Park ↔ Wastelands connector:
#   - Left side: green grass, park benches, trees fading out
#   - Right side: cracked earth, dead vegetation, rusted fences
#   - Transition: gradual color shift from green to brown/grey
#
# Wastelands ↔ City connector:
#   - Left side: barren ground, broken roads, scattered debris
#   - Right side: crumbling concrete, dark alleys, flickering neon
#   - Transition: gradual shift from open barren to dense urban decay
#
extends Node

## Connector theme definitions. Each entry describes the visual transition
## between two adjacent regions for tilemap/art reference.
const CONNECTOR_THEMES := {
	"park_to_wastelands": {
		"left_palette": "park_green",
		"right_palette": "wasteland_barren",
		"transition_type": "gradient",
		"description": "Green park fading into cracked barren earth",
		"scene_path": "res://scenes/overworld/connector_park_wastelands.tscn",
		"left_color": Color(0.29, 0.49, 0.25),
		"right_color": Color(0.55, 0.42, 0.24),
	},
	"wastelands_to_city": {
		"left_palette": "wasteland_barren",
		"right_palette": "city_decay",
		"transition_type": "gradient",
		"description": "Barren wasteland transitioning to crumbling urban decay",
		"scene_path": "res://scenes/overworld/connector_wastelands_city.tscn",
		"left_color": Color(0.55, 0.42, 0.24),
		"right_color": Color(0.16, 0.16, 0.21),
	},
}


## Returns the theme data for a given connector.
func get_connector_theme(connector_id: String) -> Dictionary:
	return CONNECTOR_THEMES.get(connector_id, {})
