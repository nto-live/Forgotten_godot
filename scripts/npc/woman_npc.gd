class_name WomanNPC
extends NPCBase
## The Woman NPC - heals Charlie, gives quests, builds relationship.
## Now integrates with DialogueManager for conversation flow.
## Legacy behavior preserved in _fallback_interaction() for safety.

var heal_count := 0


func _ready() -> void:
	super._ready()
	npc_name = "Woman"
	npc_id = "woman"
	presence_context = PresenceContext.OVERWORLD
	roles = ["QuestGiver"]
	dialogue_lines = [
		"You look hurt. Let me help you.",
		"Be careful out there, Charlie.",
	]


## Fallback interaction if dialogue data is missing.
## Preserves the original hardcoded behavior.
func _fallback_interaction() -> void:
	var stats := GameManager.player_stats
	if not stats:
		return

	# Heal the player
	if stats.life < stats.max_life:
		stats.heal(GameConfig.WOMAN_HEAL_AMOUNT)
		heal_count += 1
		AudioManager.play_sfx("heal")

		# Track for sabbatical
		if heal_count >= 3:
			var sabbatical := get_tree().get_first_node_in_group("sabbatical")
			if sabbatical and sabbatical.has_method("register_npc_interaction"):
				sabbatical.register_npc_interaction("Woman_MultipleHeals")

	# Check cake quest via legacy path
	if DialogueManager.is_quest_active("cake_quest") and stats.has_item("FlourBag"):
		stats.remove_item("FlourBag")
		stats.add_xp(GameConfig.CAKE_QUEST_XP)
		RelationshipTracker.change_relationship("woman", 2)

		var sabbatical := get_tree().get_first_node_in_group("sabbatical")
		if sabbatical and sabbatical.has_method("register_npc_interaction"):
			sabbatical.register_npc_interaction("Woman_CakeQuest")
