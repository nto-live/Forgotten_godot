class_name CharlieSabbatical
extends Node
## Manages Charlie's hidden sabbatical mechanic.
## A missable secret that dramatically changes late game.
##
## TRIGGER REQUIREMENTS (ALL must be met):
## 1. Specific rare items collected (hidden in optional level areas)
## 2. NPC relationships built through dialogue and side quests
## 3. Dog companion adopted
## 4. A specific hidden interaction triggered (piano in cathedral)
##
## REWARDS ON RETURN:
## - Permanent +50% Max Life, +100% Max Ammo
## - Machine Gun weapon unlock
## - Monster Dog upgrade
## - Changed world state

signal sabbatical_triggered
signal sabbatical_completed

# Trigger requirements
var required_items: Array[String] = [
	"VintageWineBottle",
	"GoldenPocketWatch",
	"OperaTicketStub",
	"FamilyPhotograph",
	"SilverCigarCase",
]

var required_npc_interactions: Array[String] = [
	"Woman_CakeQuest",
	"Woman_MultipleHeals",
	"Woman_DeepConversation",
	"Bartender_TrustBuilt",
	"Priest_Confession",
]

# State
var sabbatical_active := false
var sabbatical_completed_flag := false
var has_dog_companion := false
var hidden_trigger_activated := false
var npc_interactions_completed: Array[String] = []
var pois_cleared := 0
var pois_cleared_at_start := 0
var pois_to_complete := 5

# Bonuses
var bonus_max_life_multiplier := 0.5
var bonus_max_ammo_multiplier := 1.0
var bonus_damage := 2
var bonus_speed := 1.3

# Machine gun
var machine_gun_unlocked := false
var machine_gun_ammo := 0
var machine_gun_max_ammo := 100
var machine_gun_fire_rate := 0.08
var machine_gun_cooldown := 0.0
var machine_gun_damage := 2
var machine_gun_speed := 288.0

# Monster dog
var monster_dog_unlocked := false


func _ready() -> void:
	add_to_group("sabbatical")


func _process(delta: float) -> void:
	if machine_gun_cooldown > 0:
		machine_gun_cooldown -= delta
	
	if not sabbatical_active and not sabbatical_completed_flag:
		_check_trigger()
	
	if sabbatical_active:
		_check_completion()
	
	# Machine gun continuous fire
	if machine_gun_unlocked and Input.is_action_pressed("attack_ranged") and machine_gun_ammo > 0:
		_fire_machine_gun()


func _check_trigger() -> void:
	var stats := GameManager.player_stats
	if not stats:
		return
	
	# Check items
	for item in required_items:
		if not stats.has_item(item):
			return
	
	# Check NPC interactions
	for interaction in required_npc_interactions:
		if interaction not in npc_interactions_completed:
			return
	
	# Check dog
	if not has_dog_companion:
		return
	
	# Check hidden trigger
	if not hidden_trigger_activated:
		return
	
	# All requirements met
	_trigger_sabbatical()


func _trigger_sabbatical() -> void:
	sabbatical_active = true
	pois_cleared_at_start = pois_cleared
	sabbatical_triggered.emit()


func _check_completion() -> void:
	var pois_during := pois_cleared - pois_cleared_at_start
	if pois_during >= pois_to_complete:
		_complete_sabbatical()


func _complete_sabbatical() -> void:
	sabbatical_active = false
	sabbatical_completed_flag = true
	
	_apply_stat_bonuses()
	_unlock_machine_gun()
	_upgrade_dog_to_monster()
	
	sabbatical_completed.emit()


func _apply_stat_bonuses() -> void:
	var stats := GameManager.player_stats
	if not stats:
		return
	
	var hp_bonus := roundi(stats.max_life * bonus_max_life_multiplier)
	var ammo_bonus := roundi(stats.max_ammo * bonus_max_ammo_multiplier)
	
	stats.max_life += hp_bonus
	stats.max_ammo += ammo_bonus
	stats.life = stats.max_life
	stats.ammo = stats.max_ammo
	
	# Apply speed bonus to player controller
	var players := get_tree().get_nodes_in_group("player")
	for p in players:
		if p.has_method("set_speed_multiplier"):
			p.set_speed_multiplier(bonus_speed)


func _unlock_machine_gun() -> void:
	machine_gun_unlocked = true
	machine_gun_ammo = machine_gun_max_ammo
	var stats := GameManager.player_stats
	if stats:
		stats.add_item("MachineGun")
	AbilityCelebration.celebrate("Machine Gun", "Hold fire to unleash rapid shots!")


func _upgrade_dog_to_monster() -> void:
	monster_dog_unlocked = true
	var dog := get_tree().get_first_node_in_group("dog_companion")
	if dog and dog.has_method("upgrade_to_monster"):
		dog.upgrade_to_monster()


func _fire_machine_gun() -> void:
	if machine_gun_cooldown > 0 or machine_gun_ammo <= 0:
		return
	
	machine_gun_cooldown = machine_gun_fire_rate
	machine_gun_ammo -= 1
	
	# Spawn projectile
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var player := players[0]
	
	var facing_right := true
	if player.has_method("get") and "facing_right" in player:
		facing_right = player.facing_right
	
	var dir := Vector2.RIGHT if facing_right else Vector2.LEFT
	# Add spread
	var spread := randf_range(-5.0, 5.0)
	dir = dir.rotated(deg_to_rad(spread))
	
	var proj_scene := preload("res://scenes/projectile.tscn") if ResourceLoader.exists("res://scenes/projectile.tscn") else null
	if proj_scene:
		var proj := proj_scene.instantiate()
		get_tree().current_scene.add_child(proj)
		proj.global_position = player.global_position + Vector2(8.0 if facing_right else -8.0, 0)
		if proj.has_method("setup"):
			proj.setup(dir, machine_gun_speed, machine_gun_damage)
	
	AudioManager.play_sfx("machinegun")


# Public API
func register_npc_interaction(interaction_name: String) -> void:
	if interaction_name not in npc_interactions_completed:
		npc_interactions_completed.append(interaction_name)


func set_dog_companion(adopted: bool) -> void:
	has_dog_companion = adopted


func activate_hidden_trigger(trigger_name: String) -> void:
	if trigger_name == "PianoInteraction":
		hidden_trigger_activated = true


func increment_pois_cleared() -> void:
	pois_cleared += 1


func get_damage_bonus() -> int:
	return bonus_damage if sabbatical_completed_flag else 0


func get_speed_multiplier() -> float:
	return bonus_speed if sabbatical_completed_flag else 1.0


func is_sabbatical_completed() -> bool:
	return sabbatical_completed_flag


func is_machine_gun_unlocked() -> bool:
	return machine_gun_unlocked


func refill_machine_gun_ammo(amount: int) -> void:
	if not machine_gun_unlocked:
		return
	machine_gun_ammo = mini(machine_gun_ammo + amount, machine_gun_max_ammo)
