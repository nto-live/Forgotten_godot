class_name NPCStoryline
extends Resource
## Defines a multi-part NPC story arc that unfolds over the game.

@export var npc_id: String = ""  ## Which NPC this storyline belongs to
@export var chapters: Array[StorylineChapter] = []  ## Ordered list of chapters
@export var route_requirement: String = ""  ## "", "mobster", or "musician" — route-exclusive storylines
