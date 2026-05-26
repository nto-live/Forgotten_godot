# scripts/npc/broken_ski_slope/stationmaster_recording.gd
# Stationmaster Recording — OneTimeEncounter at Summit Lifthouse (2,0).
# Holographic NPC; plays a pre-collapse log entry and writes a lore flag.
extends "res://scripts/npc/npc_base.gd"

var has_played: bool = false


func _ready() -> void:
	npc_id = "stationmaster_recording"
	npc_name = "Stationmaster Recording"
	presence_context = PresenceContext.ONE_TIME_ENCOUNTER
	roles = ["Lore"]
	super._ready()
	_check_state()


func _check_state() -> void:
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("is_resolved"):
		has_played = placement_reg.is_resolved(npc_id)


func _fallback_interaction() -> void:
	if not has_played:
		_play_recording()


func _play_recording() -> void:
	has_played = true
	var placement_reg = get_node_or_null("/root/PlacementRegistry")
	if placement_reg and placement_reg.has_method("mark_resolved"):
		placement_reg.mark_resolved(npc_id)
	# Lore flag consumed by late-game finale
	var game_mgr = get_node_or_null("/root/GameManager")
	if game_mgr and game_mgr.has_method("set_lore_flag"):
		game_mgr.set_lore_flag("stationmaster_log_heard")
