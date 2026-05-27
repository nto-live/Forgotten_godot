class_name WeaponRegistry
extends Node
## Central registry of all weapons in the game.
## Access via WeaponRegistry.get_weapon(id) to get a WeaponData instance.

static var _weapons: Dictionary = {}
static var _initialized := false


static func _ensure_init() -> void:
	if _initialized:
		return
	_initialized = true
	
	# --- Fists (default, no weapon) ---
	_register("fists", "Fists", 2, 100.0, 0.2, 0.0, Color(1.0, 1.0, 1.0), {
		"description": "Bare knuckles. Fast but short range."
	})
	
	# --- Swords ---
	_register("rusty_blade", "Rusty Blade", 3, 110.0, 0.2, 4.0, Color(0.7, 0.7, 0.75), {
		"description": "A dull blade. Better than fists.",
	})
	_register("switchblade", "Switchblade", 3, 80.0, 0.12, 2.0, Color(0.8, 0.85, 0.9), {
		"crit_chance": 0.2,
		"description": "Lightning fast. 20% chance to crit.",
	})
	_register("katana", "Katana", 4, 120.0, 0.18, 8.0, Color(0.9, 0.95, 1.0), {
		"armor_pierce": true,
		"reach_multiplier": 1.3,
		"description": "Long reach. Cuts through shields.",
	})
	_register("flaming_sword", "Flaming Sword", 4, 100.0, 0.2, 4.0, Color(1.0, 0.5, 0.1), {
		"fire_damage": 1,
		"description": "Sets enemies on fire for extra damage.",
	})
	
	# --- Clubs ---
	_register("wooden_bat", "Wooden Bat", 3, 140.0, 0.28, 6.0, Color(0.6, 0.4, 0.2), {
		"description": "Heavy swing. Strong knockback.",
	})
	_register("lead_pipe", "Lead Pipe", 4, 160.0, 0.3, 4.0, Color(0.5, 0.5, 0.55), {
		"stun_duration": 0.3,
		"description": "Massive knockback. Brief stun on hit.",
	})
	_register("spiked_bat", "Spiked Bat", 5, 150.0, 0.3, 6.0, Color(0.4, 0.1, 0.1), {
		"crit_chance": 0.15,
		"description": "Brutal. High damage with crit chance.",
	})
	
	# --- Canes ---
	_register("walking_cane", "Walking Cane", 2, 90.0, 0.15, 10.0, Color(0.3, 0.2, 0.1), {
		"reach_multiplier": 1.4,
		"description": "Long poke range. Very fast.",
	})
	_register("sword_cane", "Sword Cane", 3, 100.0, 0.15, 10.0, Color(0.8, 0.8, 0.85), {
		"armor_pierce": true,
		"reach_multiplier": 1.4,
		"description": "Hidden blade. Fast, long, pierces shields.",
	})
	_register("vampiric_cane", "Vampiric Cane", 2, 90.0, 0.18, 8.0, Color(0.5, 0.0, 0.2), {
		"lifesteal": true,
		"reach_multiplier": 1.3,
		"description": "Drains life from enemies on kill.",
	})
	
	# --- Golf Clubs ---
	_register("nine_iron", "9-Iron", 3, 180.0, 0.32, 8.0, Color(0.7, 0.75, 0.7), {
		"description": "Sends enemies flying. Huge knockback.",
	})
	_register("driver", "Driver", 5, 200.0, 0.4, 10.0, Color(0.85, 0.8, 0.3), {
		"stun_duration": 0.5,
		"description": "Slow but devastating. Max knockback + stun.",
	})
	_register("putter", "Putter", 2, 120.0, 0.14, 12.0, Color(0.6, 0.65, 0.6), {
		"crit_chance": 0.25,
		"reach_multiplier": 1.5,
		"description": "Precise. Long range, high crit chance.",
	})
	
	# --- 1001 Procedurally Generated Weapons ---
	for i in range(1001):
		var weapon_id := "proc_weapon_%d" % i
		
		var prefixes := ["Shadow", "Golden", "Rusty", "Vampiric", "Polished", "Cursed", "Heavy", "Light", "Silent", "Brutal", "Elite", "Grand", "Slick", "Raging", "Swift"]
		var cores := ["Blade", "Pipe", "Bat", "Cane", "Iron", "Hammer", "Club", "Katana", "Sabre", "Scepter", "Axe", "Cleaver", "Staff"]
		var suffixes := ["of Power", "of Agility", "of Fire", "of Storms", "of Doom", "of the Syndicate", "of the Don", "of the Underworld", "of Retribution", "of Frost"]
		
		# Generate a deterministic name based on index
		var prefix: String = prefixes[i % prefixes.size()]
		var core: String = cores[(i / prefixes.size()) % cores.size()]
		var suffix: String = suffixes[(i / (prefixes.size() * cores.size())) % suffixes.size()]
		var w_name := "%s %s %s" % [prefix, core, suffix]
		
		# Deterministic stats
		var dmg := 2 + (i % 6)
		var kb := 80.0 + float((i * 13) % 150)
		var speed := 0.1 + float((i * 7) % 40) / 100.0
		var range_b := 2.0 + float((i * 3) % 12)
		
		# Color
		var h := float(i * 37 % 360) / 360.0
		var s := 0.6 + float(i % 5) * 0.1
		var v := 0.8 + float(i % 3) * 0.1
		var col := Color.from_hsv(h, s, v)
		
		var extras := {
			"description": "A rare procedural weapon variant. Number %d of 1001." % (i + 1)
		}
		if i % 7 == 0:
			extras["lifesteal"] = true
		if i % 9 == 0:
			extras["armor_pierce"] = true
		if i % 5 == 0:
			extras["crit_chance"] = 0.1 + float(i % 4) * 0.05
		if i % 11 == 0:
			extras["stun_duration"] = 0.2 + float(i % 3) * 0.1
		if i % 13 == 0:
			extras["fire_damage"] = 1 + (i % 2)
			
		_register(weapon_id, w_name, dmg, kb, speed, range_b, col, extras)



static func _register(id: String, wname: String, dmg: int, kb: float, speed: float, range_b: float, col: Color, extras: Dictionary = {}) -> void:
	var w := WeaponData.new()
	w.weapon_id = id
	w.weapon_name = wname
	w.damage = dmg
	w.knockback_force = kb
	w.attack_speed = speed
	w.range_bonus = range_b
	w.color = col
	w.lifesteal = extras.get("lifesteal", false)
	w.armor_pierce = extras.get("armor_pierce", false)
	w.crit_chance = extras.get("crit_chance", 0.0)
	w.stun_duration = extras.get("stun_duration", 0.0)
	w.fire_damage = extras.get("fire_damage", 0)
	w.reach_multiplier = extras.get("reach_multiplier", 1.0)
	w.description = extras.get("description", "")
	_weapons[id] = w


static func get_weapon(id: String) -> WeaponData:
	_ensure_init()
	if _weapons.has(id):
		return _weapons[id]
	return _weapons.get("fists")


static func get_all_weapon_ids() -> Array:
	_ensure_init()
	return _weapons.keys()


static func get_all_weapons() -> Array:
	_ensure_init()
	return _weapons.values()
