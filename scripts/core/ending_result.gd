class_name EndingResult
extends Resource
## Represents the calculated ending for the player based on their choices.

@export var ending_type: String = ""  ## "mobster", "musician", "neutral"
@export var variant: String = ""  ## "kill", "befriend"
@export var relationship_modifier: String = ""  ## "loved", "respected", "feared"
@export var cutscene_id: String = ""  ## Which ending animation to play
@export var credits_text: String = ""  ## Ending-specific credits/summary
