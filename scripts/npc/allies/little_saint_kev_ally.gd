# scripts/npc/allies/little_saint_kev_ally.gd
# Little Saint Kev — Ally Combat Script
# Screaming Psalm: sonic AOE that damages all enemies within range on cooldown.
class_name LittleSaintKevAlly
extends "res://scripts/npc/ally_npc.gd"


func _ready() -> void:
	npc_id = "little_saint_kev"
	npc_name = "Little Saint Kev"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — AOE sonic attack
	ally_health = 80.0
	ally_max_health = 80.0
	ally_damage = 18.0
	ally_attack_range = 96.0  # AOE radius around self
	ally_attack_cooldown = 3.0  # Slow cooldown for powerful AOE

	follow_distance = 40.0
	follow_speed = 140.0

	super._ready()


## Override assist_in_combat to perform Screaming Psalm sonic AOE.
## Damages ALL enemies within attack range of self, not just one target.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	if _attack_timer > 0.0:
		return
	_perform_screaming_psalm()
	_attack_timer = ally_attack_cooldown


func _perform_screaming_psalm() -> void:
	var enemies := get_tree().get_nodes_in_group("enemies")
	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D:
			continue
		var dist := global_position.distance_to(enemy.global_position)
		if dist <= ally_attack_range:
			if enemy.has_method("take_damage"):
				enemy.take_damage(ally_damage)


## Override _perform_attack since we use AOE instead of single-target.
func _perform_attack() -> void:
	_perform_screaming_psalm()
