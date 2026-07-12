class_name StorylineChapter
extends Resource
## A single chapter in an NPC's storyline arc.

@export var id: String = ""  ## Unique chapter identifier
@export var trigger_condition: String = ""  ## Flag or condition required to start this chapter
@export var dialogue_id: String = ""  ## Dialogue to play for this chapter
@export var outcome_flags: Array[String] = []  ## Flags set when chapter completes
@export var next_chapter_id: String = ""  ## ID of the next chapter (empty if final)
