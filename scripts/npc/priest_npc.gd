class_name PriestNPC
extends NPCBase
## Father Dominic — the Cathedral priest who exchanges the Crucifix for the Sewer Key.


func start_interaction() -> void:
	is_interacting = true
	interaction_started.emit()

	var stats = GameManager.player_stats
	var conversation: Dictionary

	if stats and stats.has_item("Crucifix"):
		# Exchange: remove crucifix, grant sewer key
		stats.remove_item("Crucifix")
		stats.add_item("SewerKey")
		AudioManager.play_sfx("levelup")
		AbilityCelebration.celebrate("Sewer Key", "Opens the passage to the sewers!")
		conversation = {
			"lines": [{"text": "You found the sacred crucifix! Take this key — it opens the old sewer passage beneath the district."}],
			"choices": []
		}
	elif stats and stats.has_item("SewerKey"):
		conversation = {
			"lines": [{"text": "The sewers await you. Be careful down there, child."}],
			"choices": []
		}
	else:
		conversation = {
			"lines": [{"text": "I've lost a sacred crucifix from the cathedral altar. If you find it in the depths, please return it to me."}],
			"choices": []
		}

	if DialogueUI and DialogueUI.has_method("open_dialogue"):
		DialogueUI.open_dialogue(npc_id, npc_name, conversation)
	get_tree().paused = true
