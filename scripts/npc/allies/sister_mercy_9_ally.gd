# scripts/npc/allies/sister_mercy_9_ally.gd
# Sister Mercy-9 — Ally Combat Script
# Combat medic: heals the player periodically instead of attacking enemies.
class_name SisterMercy9Ally
extends "res://scripts/npc/ally_npc.gd"

## Amount of health restored per heal tick.
@export var heal_amount: float = 15.0

## Range within which the player must be to receive healing.
@export var heal_range: float = 80.0


func _ready() -> void:
	npc_id = "sister_mercy_9"
	npc_name = "Sister Mercy-9"
	presence_context = PresenceContext.SIDE_SCROLLER_MISSION
	roles = ["Ally"]

	# Combat stats — medic (no attack damage)
	ally_health = 90.0
	ally_max_health = 90.0
	ally_damage = 0.0  # Does not attack
	ally_attack_range = 80.0  # Heal range
	ally_attack_cooldown = 4.0  # Heal cooldown

	follow_distance = 32.0  # Stays close to player
	follow_speed = 155.0

	super._ready()


## Override assist_in_combat to heal the player instead of attacking.
func assist_in_combat() -> void:
	if _is_downed or not follow_player:
		return
	if _attack_timer > 0.0:
		return
	_heal_player()
	_attack_timer = ally_attack_cooldown


func _heal_player() -> void:
	var player := _get_player()
	if player == null:
		return

	var dist := global_position.distance_to(player.global_position)
	if dist > heal_range:
		return

	if player.has_method("heal"):
		player.heal(heal_amount)
	elif player.has_method("take_damage"):
		# Negative damage as healing fallback
		player.take_damage(-heal_amount)


## Override _perform_attack — Sister Mercy-9 does not attack.
func _perform_attack() -> void:
	_heal_player()


## Override _process_combat to always follow player instead of chasing enemies.
func _process_combat(_delta: float) -> void:
	# Medic ignores enemies and stays near the player
	_process_follow(_delta)
	if _attack_timer <= 0.0:
		_heal_player()
		_attack_timer = ally_attack_cooldown
