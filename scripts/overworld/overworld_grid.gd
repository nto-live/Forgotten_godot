class_name OverworldGrid
extends Resource
## Data structure representing the overworld as a grid of screens.
## Each screen is a large explorable area (2560×480 pixels).
## Grid dimensions default to 8×6 (city_center) but can be overridden via
## create_with_size() for other regions.

const DEFAULT_GRID_WIDTH := 8
const DEFAULT_GRID_HEIGHT := 6
const SCREEN_WIDTH := 2560   # pixels per screen
const SCREEN_HEIGHT := 480   # pixels per screen

## Effective grid dimensions (may differ from defaults for non-city regions).
var GRID_WIDTH: int = DEFAULT_GRID_WIDTH
var GRID_HEIGHT: int = DEFAULT_GRID_HEIGHT

## Screen types define the general theme/content of each screen.
enum ScreenType { RESIDENTIAL, COMMERCIAL, INDUSTRIAL, PARK, WATER, DOCK, CATHEDRAL, SEWER_DISTRICT, WASTELAND, RUINS }

## Data per screen
var screen_types: Array = []       # 2D array of ScreenType
var screen_pois: Dictionary = {}   # Vector2i -> Array of POI data
var screen_locked: Dictionary = {} # Vector2i -> bool (true = inaccessible)


func _init() -> void:
	_build_grid(GRID_WIDTH, GRID_HEIGHT)


## Factory: create a grid with custom dimensions.
static func create_with_size(width: int, height: int) -> OverworldGrid:
	var g := OverworldGrid.new()
	g.GRID_WIDTH = width
	g.GRID_HEIGHT = height
	g._build_grid(width, height)
	return g


func _build_grid(width: int, height: int) -> void:
	screen_types.clear()
	screen_types.resize(height)
	for row in height:
		screen_types[row] = []
		screen_types[row].resize(width)
		for col in width:
			screen_types[row][col] = ScreenType.RESIDENTIAL


func get_screen_type(col: int, row: int) -> int:
	if col < 0 or col >= GRID_WIDTH or row < 0 or row >= GRID_HEIGHT:
		return -1
	return screen_types[row][col]


func set_screen_type(col: int, row: int, screen_type: int) -> void:
	if col >= 0 and col < GRID_WIDTH and row >= 0 and row < GRID_HEIGHT:
		screen_types[row][col] = screen_type


func is_valid_screen(col: int, row: int) -> bool:
	return col >= 0 and col < GRID_WIDTH and row >= 0 and row < GRID_HEIGHT


func is_screen_locked(col: int, row: int) -> bool:
	return screen_locked.get(Vector2i(col, row), false)


func lock_screen(col: int, row: int) -> void:
	screen_locked[Vector2i(col, row)] = true


func unlock_screen(col: int, row: int) -> void:
	screen_locked.erase(Vector2i(col, row))


func add_poi(col: int, row: int, poi_data: Dictionary) -> void:
	var key := Vector2i(col, row)
	if key not in screen_pois:
		screen_pois[key] = []
	screen_pois[key].append(poi_data)


func get_pois(col: int, row: int) -> Array:
	return screen_pois.get(Vector2i(col, row), [])


## Convert a world position to the screen grid coordinate it falls within.
func world_to_screen(world_pos: Vector2) -> Vector2i:
	var col := int(world_pos.x) / SCREEN_WIDTH
	var row := int(world_pos.y) / SCREEN_HEIGHT
	return Vector2i(clampi(col, 0, GRID_WIDTH - 1), clampi(row, 0, GRID_HEIGHT - 1))


## Get the top-left world position of a screen.
func screen_to_world(col: int, row: int) -> Vector2:
	return Vector2(col * SCREEN_WIDTH, row * SCREEN_HEIGHT)
