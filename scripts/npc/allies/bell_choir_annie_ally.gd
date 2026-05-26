# scripts/npc/allies/bell_choir_annie_ally.gd
# Bell Choir Annie — Ally Combat Script
# Throwing knife support: fast projectiles with moderate damage.
class_name BellChoirAnnieAlly
extends "res://scripts/npc/ally_npc.gd"

## Speed of thrown knives.
@export var knife_speed: float = 350.0


func _ready() -> void:
	npc_id = "bell_choir_annie"
	npc_name = "Bell Choir Annie"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — fast throwing knives, moderate damage
	ally_health = 75.0
	ally_max_health = 75.0
	ally_damage = 14.0
	ally_attack_range = 112.0
	ally_attack_cooldown = 1.0  # Fast attack speed

	follow_distance = 44.0
	follow_speed = 155.0

	super._ready()


## Override assist_in_combat for throwing knife behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		if _attack_timer <= 0.0:
			_throw_knife()
			_attack_timer = ally_attack_cooldown


func _throw_knife() -> void:
	if _target == null or not is_instance_valid(_target):
		return

	var dist := global_position.distance_to(_target.global_position)
	if dist <= ally_attack_range and _target.has_method("take_damage"):
		_target.take_damage(ally_damage)


## Override _perform_attack to use knife throw.
func _perform_attack() -> void:
	_throw_knife()
