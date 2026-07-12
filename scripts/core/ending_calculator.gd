extends Node
## Determines which ending the player receives based on route affinity,
## NPC relationships, and Final Boss choice.

const MOBSTER_THRESHOLD := -30
const MUSICIAN_THRESHOLD := 30

## Key NPC IDs used for relationship modifier calculation.
const KEY_NPC_IDS := ["father", "maestro_velluto", "woman"]

## Relationship value considered "high" for ending modifiers.
const HIGH_RELATIONSHIP_THRESHOLD := 3


## Calculates the ending based on current game state.
## Called after the Final Boss encounter resolves.
func calculate_ending():
	var _EndingResult = preload("res://scripts/core/ending_result.gd")
	var result = _EndingResult.new()

	var affinity: int = StoryManager.get_affinity()
	var boss_killed: bool = StoryManager.has_flag("final_boss_killed")
	var boss_befriended: bool = StoryManager.has_flag("final_boss_befriended")

	# Primary: route affinity determines base ending type
	result.ending_type = _determine_ending_type(affinity)

	# Tertiary: Final Boss kill/befriend determines animation variant
	if boss_killed:
		result.variant = "kill"
	elif boss_befriended:
		result.variant = "befriend"
	else:
		# Default to kill if neither flag is set (edge case)
		result.variant = "kill"

	# Secondary: NPC relationships modify ending details
	result.relationship_modifier = _determine_relationship_modifier()

	# Determine cutscene ID based on ending type and variant
	result.cutscene_id = "ending_" + result.variant

	# Generate credits text
	result.credits_text = _generate_credits_text(result)

	return result


## Determines the base ending type from route affinity.
func _determine_ending_type(affinity: int) -> String:
	if affinity < MOBSTER_THRESHOLD:
		return "mobster"
	elif affinity > MUSICIAN_THRESHOLD:
		return "musician"
	else:
		return "neutral"


## Determines the relationship modifier based on key NPC relationships.
func _determine_relationship_modifier() -> String:
	var total_relationship := 0
	var npc_count := 0

	for npc_id in KEY_NPC_IDS:
		var value: int = RelationshipTracker.get_relationship(npc_id)
		total_relationship += value
		npc_count += 1

	if npc_count == 0:
		return "respected"

	var average: float = float(total_relationship) / float(npc_count)

	if average >= HIGH_RELATIONSHIP_THRESHOLD:
		return "loved"
	elif average >= 0:
		return "respected"
	else:
		return "feared"


## Generates ending-specific credits text.
func _generate_credits_text(result) -> String:
	match result.ending_type:
		"mobster":
			if result.variant == "befriend" and result.relationship_modifier == "loved":
				return "The Redeemed Mobster — You found redemption through unlikely bonds."
			else:
				return "The Dark Mobster — Power consumed everything in its path."
		"musician":
			if result.variant == "befriend" and result.relationship_modifier == "loved":
				return "The True Musician — Your music healed the world."
			elif result.variant == "kill":
				return "The Tragic Musician — Art could not save everyone."
			else:
				return "The Musician — Your songs echo through the streets."
		"neutral":
			if result.relationship_modifier == "loved":
				return "The Balanced Path — You walked between worlds and found peace."
			else:
				return "The Lonely Path — Neither world claimed you as its own."
		_:
			return "The End."
