# scripts/npc/allies/benny_the_bellringer_ally.gd
# Benny the Bellringer — Ally Combat Script
# Perfect-accuracy revolver with low fire rate. Hits apply "Ring Out" stun.
class_name BennyTheBellringerAlly
extends "res://scripts/npc/ally_npc.gd"

## Duration of the Ring Out stun effect in seconds.
@export var stun_duration: float = 1.5


func _ready() -> void:
	npc_id = "benny_the_bellringer"
	npc_name = "Benny the Bellringer"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — perfect accuracy revolver, slow fire rate
	ally_health = 85.0
	ally_max_health = 85.0
	ally_damage = 25.0  # High damage per shot
	ally_attack_range = 160.0  # Long revolver range
	ally_attack_cooldown = 3.5  # Very slow fire rate

	follow_distance = 56.0
	follow_speed = 130.0

	super._ready()


## Override assist_in_combat for revolver + stun behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_perform_revolver_shot()
			_attack_timer = ally_attack_cooldown


func _perform_revolver_shot() -> void:
	if _target == null or not is_instance_valid(_target):
		return

	# Perfect accuracy — always hits if in range
	var dist := global_position.distance_to(_target.global_position)
	if dist <= ally_attack_range:
		if _target.has_method("take_damage"):
			_target.take_damage(ally_damage)
		# Apply Ring Out stun effect
		if _target.has_method("apply_stun"):
			_target.apply_stun(stun_duration)
		elif _target.has_meta("stunned"):
			_target.set_meta("stunned", true)
			_target.set_meta("stun_timer", stun_duration)


## Override _perform_attack to use revolver shot.
func _perform_attack() -> void:
	_perform_revolver_shot()
