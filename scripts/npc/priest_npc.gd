class_name PriestNPC
extends NPCBase
## Father Dominic — the Cathedral priest who exchanges the Crucifix for the Sewer Key.


func start_interaction() -> void:
	is_interacting = true
	interaction_started.emit()

	var stats = GameManager.player_stats
	var conversation: Dictionary

	if stats:
		if not stats.has_item("SewerKey"):
			# Give the sewer key immediately on the first conversation
			stats.add_item("SewerKey")
			AudioManager.play_sfx("levelup")
			AbilityCelebration.celebrate("Sewer Key", "Opens the passage to the sewers!")
			
			conversation = {
				"lines": [
					{"text": "Welcome, child. The city is falling to pieces, but perhaps you can save us. Here is the Sewer Key — it opens the old sewer passage beneath this district."},
					{"text": "To reach the next overworld map, you must travel to the far east end of this district and look for the transition path."},
					{"text": "Also, if you are looking for my lost sacred crucifix, it is hidden somewhere in the challenging, high-difficulty side-scroller missions of this district. You should search the highest platforms there."}
				],
				"choices": []
			}
		else:
			# If we already have the sewer key
			if stats.has_item("Crucifix"):
				stats.remove_item("Crucifix")
				AudioManager.play_sfx("levelup")
				conversation = {
					"lines": [
						{"text": "Ah, you found my lost sacred crucifix! Bless you, child. You have done a great deed today."},
						{"text": "Remember, the sewers await you, and the path to the next overworld map is to the far east."}
					],
					"choices": []
				}
			else:
				conversation = {
					"lines": [
						{"text": "The sewers await you. The path to the next overworld map is to the far east of this district."},
						{"text": "Please keep searching for my lost sacred crucifix on the highest platforms of the hard-difficulty side-scroller missions."}
					],
					"choices": []
				}

	if DialogueUI and DialogueUI.has_method("open_dialogue"):
		DialogueUI.open_dialogue(npc_id, npc_name, conversation)
	get_tree().paused = true
