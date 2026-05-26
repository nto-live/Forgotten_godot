# scripts/npc/broken_ski_slope/lila_in_the_ice.gd
# Lila in the Ice — OneTimeEncounter at Crevasse (1,0).
# Two-step rescue: first visit gives lock of hair, second visit after
# Frost Crawler defeat triggers rescue cutscene.
extends "res://scripts/npc/npc_base.gd"

signal lila_rescued

enum RescueState { TRAPPED, CRAWLER_DEFEATED, RESCUED }

var rescue_state: RescueState = RescueState.TRAPPED


func _ready() -> void:
	npc_id = "lila_in_the_ice"
	npc_name = "Lila"
	presence_context = PresenceContext.ONE_TIME_ENCOUNTER
	roles = ["Rescue"]
	super._ready()
	_check_rescue_state()


func _check_rescue_state() -> void:
	var dialogue_mgr = get_node_or_null("/root/DialogueManager")
	if dialogue_mgr and dialogue_mgr.has_method("evaluate_condition"):
		if dialogue_mgr.evaluate_condition("encounter_resolved_lila_in_the_ice"):
			rescue_state = RescueState.RESCUED
		elif dialogue_mgr.evaluate_condition("encounter_resolved_frost_crawler"):
			rescue_state = RescueState.CRAWLER_DEFEATED


func _fallback_interaction() -> void:
	match rescue_state:
		RescueState.TRAPPED:
			_first_visit()
		RescueState.CRAWLER_DEFEATED:
			_rescue_lila()
		RescueState.RESCUED:
			pass


func _first_visit() -> void:
	# Give lock of hair and warn about Frost Crawler
	var player_stats = get_node_or_null("/root/PlayerStats")
	if player_stats and player_stats.has_method("add_item"):
		player_stats.add_item("LilaLockOfHair")


func _rescue_lila() -> void:
	rescue_state = RescueState.RESCUED
	lila_rescued.emit()
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved(npc_id)
