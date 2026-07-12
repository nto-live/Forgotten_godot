class_name QuestObjective
extends Resource
## A single objective within a quest.

@export var id: String = ""
@export var description: String = ""
@export var type: String = ""  ## "kill", "collect", "talk", "reach_location", "deliver"
@export var target_id: String = ""  ## Enemy type, item ID, NPC ID, or location
@export var target_count: int = 1
@export var current_count: int = 0
