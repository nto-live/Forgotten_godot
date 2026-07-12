class_name QuestData
extends Resource
## Defines a quest with objectives, rewards, and unlock requirements.

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var giver_npc_id: String = ""
@export var objectives: Array = []
@export var rewards: Resource = null
@export var required_relationship: int = 0  ## Min relationship to unlock
@export var required_route: String = ""  ## "", "mobster", "musician"
@export var prerequisite_quests: Array[String] = []
