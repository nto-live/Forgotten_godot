class_name NPCDefinition
extends Resource
## Data-driven NPC definition resource.
## Defines an NPC's identity, job, schedule, dialogue, quests, and appearance.

@export var id: String = ""
@export var display_name: String = ""
@export var job_type: String = ""  ## "shopkeeper", "quest_giver", "hint_free", "hint_paid", "civilian"
@export var home_region: String = ""  ## "park", "wastelands", "city"
@export var schedule: Array[ScheduleEntry] = []
@export var dialogue_file: String = ""  ## Path to dialogue JSON data
@export var quests: Array[String] = []  ## Quest IDs this NPC offers
@export var shop_inventory: String = ""  ## Path to shop data (if shopkeeper)
@export var sprite: Texture2D = null
@export var is_rescueable: bool = false
@export var rescue_location: String = ""  ## Where they're found if rescueable
