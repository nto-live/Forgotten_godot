# scripts/npc/allies/batch_ally.gd
# Batch Ally — Generic ally template for remaining batch-flagged allies.
# Provides configurable ranged or melee behavior that other allies can extend.
class_name BatchAlly
extends "res://scripts/npc/ally_npc.gd"

## Combat style for this ally.
enum CombatStyle { MELEE, RANGED }

## The combat style this ally uses.
@export var combat_style: CombatStyle = CombatStyle.RANGED


func _ready() -> void:
	# Subclasses should set npc_id and npc_name before calling super
	if npc_id == "":
		npc_id = "batch_ally"
	if npc_name == "":
		npc_name = "Ally"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	if not has_role("Ally"):
		roles.append("Ally")

	# Apply default stats based on combat style
	_apply_style_defaults()
	super._ready()


func _apply_style_defaults() -> void:
	match combat_style:
		CombatStyle.MELEE:
			if ally_health == 100.0:  # Only set if not overridden
				ally_health = 100.0
				ally_max_health = 100.0
			if ally_damage == 10.0:
				ally_damage = 14.0
			if ally_attack_range == 64.0:
				ally_attack_range = 36.0
			if ally_attack_cooldown == 1.0:
				ally_attack_cooldown = 1.2
			follow_distance = 28.0
			follow_speed = 160.0
		CombatStyle.RANGED:
			if ally_health == 100.0:
				ally_health = 80.0
				ally_max_health = 80.0
			if ally_damage == 10.0:
				ally_damage = 12.0
			if ally_attack_range == 64.0:
				ally_attack_range = 120.0
			if ally_attack_cooldown == 1.0:
				ally_attack_cooldown = 1.5
			follow_distance = 52.0
			follow_speed = 140.0


## Override assist_in_combat with generic ranged/melee behavior.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	_find_target()
	if _target and is_instance_valid(_target):
		var dist := global_position.distance_to(_target.global_position)
		if dist <= ally_attack_range and _attack_timer <= 0.0:
			_perform_attack()
			_attack_timer = ally_attack_cooldown


## Perform attack based on combat style.
func _perform_attack() -> void:
	if _target == null or not is_instance_valid(_target):
		return
	if not _target.has_method("take_damage"):
		return

	match combat_style:
		CombatStyle.MELEE:
			_target.take_damage(ally_damage)
		CombatStyle.RANGED:
			var dist := global_position.distance_to(_target.global_position)
			if dist <= ally_attack_range:
				_target.take_damage(ally_damage)



