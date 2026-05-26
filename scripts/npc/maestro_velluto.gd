# scripts/npc/maestro_velluto.gd
# Maestro Velluto — hidden NPC in the Grand Opera Theater basement.
# Non-hostile conductor who grants the Resonant Crescendo ability if befriended,
# or drops Velluto's Baton + "Standing Ovation" achievement if killed.
# Has 1 HP and does not fight back.
class_name MaestroVelluto
extends NPCBase

signal ability_granted
signal maestro_died

const KILL_ACHIEVEMENT := "standing_ovation"
const ABILITY_ID := "resonant_crescendo"
const BATON_ITEM := "velluto_baton"

@export var max_health := 1
var health := 1
var is_dead := false
var has_granted_ability := false


func _ready() -> void:
	npc_name = "Maestro Velluto"
	npc_id = "maestro_velluto"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Trainer", "KillTarget"]
	dialogue_lines = [
		"The Maestro's hands move through the air, shaping silence into something almost audible.",
		"'You hear it, don't you? The resonance beneath everything...'",
		"'I have conducted for forty years. The orchestra left. The music did not.'"
	]

	health = max_health

	# Check if already resolved
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("is_resolved"):
		if registry.is_resolved(npc_id + "_killed"):
			is_dead = true
			visible = false
			set_process(false)
		elif registry.is_resolved(npc_id + "_befriended"):
			has_granted_ability = true

	super._ready()


## Override interaction to handle the befriend path.
func start_interaction() -> void:
	if is_dead:
		return

	is_interacting = true
	interaction_started.emit()

	if has_granted_ability:
		# Already befriended — show lore dialogue
		var started := DialogueManager.start_dialogue(npc_id + "_lore")
		if not started:
			_show_lore()
			end_interaction()
	else:
		# First interaction — teach ability
		var started := DialogueManager.start_dialogue(npc_id)
		if not started:
			_teach_ability()
			end_interaction()
		else:
			# Dialogue system will handle the flow; listen for end
			DialogueManager.dialogue_ended.connect(_on_teach_dialogue_ended, CONNECT_ONE_SHOT)


func _on_teach_dialogue_ended(_ended_npc_id: String) -> void:
	if not has_granted_ability:
		_teach_ability()
	end_interaction()


func _teach_ability() -> void:
	has_granted_ability = true

	# Persist
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("mark_resolved"):
		registry.mark_resolved(npc_id + "_befriended")

	# Grant ability
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.player_stats:
		if not game_mgr.player_stats.inventory.has(ABILITY_ID):
			game_mgr.player_stats.inventory.append(ABILITY_ID)

	# Celebration UI
	var celebration = get_node_or_null("/root/AbilityCelebration")
	if celebration and celebration.has_method("show_ability"):
		celebration.show_ability("Resonant Crescendo", "Hold Operatic Scream to charge a devastating cone attack.")

	ability_granted.emit()


func _show_lore() -> void:
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("The Maestro smiles faintly. 'Practice the crescendo, my boy. Let it build before you release.'")


## Called by the combat/damage system when the player attacks this NPC.
func take_damage(amount: int) -> void:
	if is_dead:
		return

	health -= amount
	if health <= 0:
		_die()


func _die() -> void:
	is_dead = true

	# Death dialogue
	var dialogue_ui = get_node_or_null("/root/DialogueUI")
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Maestro Velluto crumples to the floor. '...the music... stops...'")

	# Persist kill
	var registry = get_node_or_null("/root/PlacementRegistry")
	if registry and registry.has_method("mark_resolved"):
		registry.mark_resolved(npc_id + "_killed")

	# Drop baton
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.player_stats:
		if not game_mgr.player_stats.inventory.has(BATON_ITEM):
			game_mgr.player_stats.inventory.append(BATON_ITEM)

	# Unlock achievement
	var save_mgr = get_node_or_null("/root/SaveManager")
	if save_mgr and save_mgr.has_method("unlock_achievement"):
		save_mgr.unlock_achievement(KILL_ACHIEVEMENT)

	# Show achievement notification
	if dialogue_ui and dialogue_ui.has_method("show_message"):
		dialogue_ui.show_message("Achievement Unlocked: Standing Ovation — Silenced the last conductor.")

	# Hide sprite and disable
	visible = false
	set_process(false)

	maestro_died.emit()
