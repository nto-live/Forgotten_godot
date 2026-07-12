extends Node
## Manages route-specific content availability based on StoryManager affinity.
## Autoload — accessible globally as RouteSystem.

## Route thresholds — configurable.
const MOBSTER_THRESHOLD := -30
const MUSICIAN_THRESHOLD := 30


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Returns the current route based on affinity: "mobster", "musician", or "neutral".
func get_current_route() -> String:
	var affinity: int = StoryManager.get_affinity()
	if affinity < MOBSTER_THRESHOLD:
		return "mobster"
	elif affinity > MUSICIAN_THRESHOLD:
		return "musician"
	else:
		return "neutral"


## Returns true if the player is currently on the specified route.
func is_route(route_name: String) -> bool:
	return get_current_route() == route_name


## Returns true if the player qualifies for route-specific content.
## Accepts "" (any route), "mobster", "musician", or "neutral".
func meets_route_requirement(route_requirement: String) -> bool:
	if route_requirement == "":
		return true
	return is_route(route_requirement)
