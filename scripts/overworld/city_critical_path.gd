extends Node
## CriticalPathCityIntegration — adds Final Boss trigger and story choice NPC
## to the City overworld. Attach as a child of the overworld scene or add via autoload.
## This script adds itself to the scene tree when the city overworld loads.

const SCREEN_WIDTH := 2560
const SCREEN_HEIGHT := 480


func _ready() -> void:
	# Wait for the scene to be fully loaded
	await get_tree().process_frame
	_add_final_boss_trigger()
	_add_city_story_choice_npc()
	_add_city_warp_point()


func _add_final_boss_trigger() -> void:
	# Place Final Boss trigger at screen (7, 5) — last overworld screen of the city
	var trigger := Area2D.new()
	trigger.name = "FinalBossTrigger"
	trigger.set_script(load("res://scripts/overworld/final_boss_trigger.gd"))
	# Position in world coordinates: screen (7,5) center
	trigger.position = Vector2(SCREEN_WIDTH * 7 + SCREEN_WIDTH / 2, SCREEN_HEIGHT * 5 + SCREEN_HEIGHT / 2)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(40, 40)
	collision.shape = shape
	trigger.add_child(collision)

	trigger.collision_layer = 0
	trigger.collision_mask = 1  # Player layer

	get_parent().add_child(trigger)


func _add_city_story_choice_npc() -> void:
	# City story choice NPC near the Final Boss trigger
	var npc := Area2D.new()
	npc.name = "StoryChoiceNPC_City"
	# Place at screen (3, 3) — one screen before the boss
	npc.position = Vector2(SCREEN_WIDTH * 3 + SCREEN_WIDTH / 2, SCREEN_HEIGHT * 3 + SCREEN_HEIGHT / 2 + 50)

	npc.collision_layer = 0
	npc.collision_mask = 1

	var sprite := ColorRect.new()
	sprite.color = Color(0.3, 0.6, 0.9)
	sprite.size = Vector2(10, 18)
	sprite.position = Vector2(-5, -18)
	npc.add_child(sprite)

	var label := Label.new()
	label.text = "Informant"
	label.add_theme_font_size_override("font_size", 7)
	label.position = Vector2(-20, -30)
	npc.add_child(label)

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(24, 24)
	collision.shape = shape
	collision.position = Vector2(0, -9)
	npc.add_child(collision)

	npc.body_entered.connect(_on_city_story_npc_entered)
	get_parent().add_child(npc)


func _add_city_warp_point() -> void:
	# Add a warp point to the city entrance area
	var warp := Area2D.new()
	warp.set_script(load("res://scripts/overworld/warp_point.gd"))
	warp.name = "CityWarpPoint"
	# Place at screen (0, 2) — typical entrance
	warp.position = Vector2(SCREEN_WIDTH * 0 + 100, SCREEN_HEIGHT * 2 + SCREEN_HEIGHT / 2)
	warp.location_id = "city_entrance"
	warp.display_name = "City Entrance"
	warp.region = "city_center"

	warp.collision_layer = 0
	warp.collision_mask = 1

	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(16, 16)
	collision.shape = shape
	warp.add_child(collision)

	var indicator := ColorRect.new()
	indicator.name = "Indicator"
	indicator.color = Color(0.3, 0.8, 1.0, 0.6)
	indicator.size = Vector2(12, 12)
	indicator.position = Vector2(-6, -6)
	warp.add_child(indicator)

	get_parent().add_child(warp)


func _on_city_story_npc_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	if StoryManager.has_flag("city_choice_made"):
		return

	var choices := [
		{
			"text": "Threaten for information",
			"affinity_shift": -10,
			"flags": ["chose_threat", "city_choice_made"]
		},
		{
			"text": "Offer to help",
			"affinity_shift": 10,
			"flags": ["chose_help", "city_choice_made"]
		}
	]

	var choice_ui = get_tree().get_first_node_in_group("story_choice_ui")
	if choice_ui == null:
		var ui_script := load("res://scripts/ui/story_choice_ui.gd")
		if ui_script:
			choice_ui = CanvasLayer.new()
			choice_ui.set_script(ui_script)
			choice_ui.add_to_group("story_choice_ui")
			get_tree().root.add_child(choice_ui)
			await get_tree().process_frame

	if choice_ui and choice_ui.has_method("show_choices"):
		choice_ui.show_choices(choices)
