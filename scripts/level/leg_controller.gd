# scripts/level/leg_controller.gd
extends Node2D
## Controller attached to the LegRoot of side-scrolling traversal legs.
## Instantiates the player, spawns them at the correct entrance anchor, and binds exit triggers.

@export var player_scene_path := "res://scenes/player_side_scroller.tscn"

func _ready() -> void:
	# Instantiate player side-scroller scene
	var p_scene = load(player_scene_path)
	if p_scene:
		var player_instance = p_scene.instantiate() as Node2D
		add_child(player_instance)
		
		# Retrieve inbound direction and match to the correct spawn anchor
		var leg_mgr = get_node_or_null("/root/LegManager")
		var spawn_pos := Vector2.ZERO
		var marker_name := "entrance_west"
		
		if leg_mgr and not leg_mgr.current_leg_id.is_empty():
			marker_name = leg_mgr.get_inbound_entrance()
		
		if has_node("EntranceMarkers/" + marker_name):
			spawn_pos = get_node("EntranceMarkers/" + marker_name).global_position
		elif has_node("EntranceMarkers"):
			var markers = get_node("EntranceMarkers").get_children()
			if markers.size() > 0:
				spawn_pos = markers[0].global_position
		
		player_instance.global_position = spawn_pos
	
	# Automatically wire exit triggers to LegManager region transitions
	if has_node("ExitTriggers"):
		for trigger in get_node("ExitTriggers").get_children():
			if trigger is Area2D:
				var trigger_name: String = trigger.name
				if trigger_name.begins_with("exit_"):
					var side := trigger_name.substr(5) # "west", "east", "north", "south"
					trigger.body_entered.connect(_on_exit_trigger_entered.bind(side))


func _on_exit_trigger_entered(body: Node2D, side: String) -> void:
	if body is PlayerSideScroller:
		var leg_mgr = get_node_or_null("/root/LegManager")
		if leg_mgr:
			leg_mgr.call_deferred("exit_leg_to_region", side)
