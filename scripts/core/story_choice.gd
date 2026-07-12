class_name StoryChoice
extends Resource
## Defines a story decision point presented to the player.

@export var choice_text: String = ""  ## Text displayed to the player
@export var affinity_shift: int = 0  ## How much to shift route affinity
@export var flags_set: Array[String] = []  ## Flags to set when chosen
@export var prerequisites: Array[String] = []  ## Required flags to show this choice
