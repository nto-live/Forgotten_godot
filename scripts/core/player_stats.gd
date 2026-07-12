class_name PlayerStats
extends Node
## Tracks player progression: level, HP, ammo, XP, cash, inventory.

signal stats_changed
signal player_died
signal level_up(new_level: int)
signal red_orbs_changed(new_value: int)
signal luck_changed(new_value: int)
signal speed_changed(new_value: int)

var level: int = GameConfig.INITIAL_LEVEL
var xp: int = 0
var xp_to_next_level: int = GameConfig.INITIAL_XP_TO_NEXT_LEVEL
var life: int = GameConfig.INITIAL_MAX_LIFE
var max_life: int = GameConfig.INITIAL_MAX_LIFE
var ammo: int = GameConfig.INITIAL_MAX_AMMO
var max_ammo: int = GameConfig.INITIAL_MAX_AMMO
var cash: int = 0
var ticket_stubs: int = 0
var luck: int = 1
var red_orbs: int = 0
var walk_speed_level: int = 0
var inventory: Array[String] = []
var has_flour_bag: bool = false
var abilities: Array[String] = []
var equipped_weapon: String = "fists"


func take_damage(damage: int) -> void:
	var final_damage := damage
	
	# Lucifer's Crimson Cloak: convert took damage to cash
	if "def_99" in inventory:
		add_cash(damage)
		
	# Luckiest Penny Ever: 25% chance to dodge entirely
	if "def_94" in inventory and randf() < 0.25:
		final_damage = 0
		
	# Saint's Golden Halo: automatically revive once (if lethal damage)
	var will_revive := false
	if final_damage >= life and "def_97" in inventory:
		will_revive = true
		
	if final_damage > 0:
		# Calculate OP items
		if "def_91" in inventory or "def_96" in inventory:
			final_damage = 1 # Capped to 1
		elif "def_92" in inventory:
			final_damage = maxi(1, final_damage - 5)
		else:
			# Flat defense reduction for standard items def_1 to def_75
			var standard_def := 0
			for item in inventory:
				if item.begins_with("def_"):
					var num := item.substr(4).to_int()
					if num >= 1 and num <= 75:
						standard_def += 1
			if standard_def > 0:
				var reduction := standard_def
				final_damage = maxi(1, final_damage - reduction)
				
		# Cursed items multipliers (Mark of the Damned)
		if "def_77" in inventory:
			final_damage *= 2
			
	if will_revive:
		remove_item("def_97")
		life = max_life
		stats_changed.emit()
		AudioManager.play_sfx("levelup")
		return
		
	life = maxi(0, life - final_damage)
	stats_changed.emit()
	AudioManager.play_sfx("hit")
	if life <= 0:
		player_died.emit()


func heal(amount: int) -> void:
	life = mini(life + amount, max_life)
	stats_changed.emit()


func increase_max_life(amount: int) -> void:
	max_life += amount
	life = max_life
	stats_changed.emit()


func increase_max_ammo(amount: int) -> void:
	max_ammo += amount
	ammo = max_ammo
	stats_changed.emit()


func add_xp(xp_amount: int) -> void:
	xp += xp_amount
	while xp >= xp_to_next_level:
		xp -= xp_to_next_level
		_level_up()
	stats_changed.emit()


func _level_up() -> void:
	level += 1
	max_life += 1
	max_ammo += 1
	life = max_life
	ammo = max_ammo
	xp_to_next_level = roundi(xp_to_next_level * GameConfig.XP_LEVEL_SCALING)
	AudioManager.play_sfx("levelup")
	level_up.emit(level)


func add_cash(amount: int) -> void:
	cash += amount
	stats_changed.emit()


func get_ticket_stubs() -> int:
	return ticket_stubs


func add_ticket_stubs(amount: int) -> void:
	ticket_stubs += amount
	stats_changed.emit()


func spend_ticket_stubs(amount: int) -> bool:
	if ticket_stubs >= amount:
		ticket_stubs -= amount
		stats_changed.emit()
		return true
	return false


func use_ammo(amount: int) -> void:
	ammo = maxi(0, ammo - amount)
	stats_changed.emit()


func restore_ammo(amount: int) -> void:
	ammo = mini(ammo + amount, max_ammo)
	stats_changed.emit()


func has_ammo() -> bool:
	return ammo > 0


func add_item(item_name: String) -> bool:
	## Adds an item to inventory. Returns true if accepted, false if rejected.
	## Already-owned items are accepted (no-op) so dupes don't waste pickups.
	## Quest items and defensive items bypass INVENTORY_MAX_SLOTS.
	if item_name in inventory:
		return true
	if not item_name.begins_with("def_") and item_name != "DoomsdayMusicBox" and item_name not in GameConfig.QUEST_ITEMS and inventory.size() >= GameConfig.INVENTORY_MAX_SLOTS:
		return false
	inventory.append(item_name)
	
	# Cursed/Broken instant collection effects
	match item_name:
		"def_76": # Cursed Iron Shackles: +5 Max Life, -8 Max Ammo
			increase_max_life(5)
			max_ammo = maxi(1, max_ammo - 8)
			ammo = mini(ammo, max_ammo)
		"def_77": # Mark of the Damned: +8 Max Life
			increase_max_life(8)
			add_cash(500)
		"def_78": # Voodoo Doll of the Boss: +10 Max Life, reduces Cash to 0
			increase_max_life(10)
			cash = 0
		"def_79": # Demon Eyes Amulet: +4 Max Life, reduces standard ammo to 0
			increase_max_life(4)
			add_xp(150)
			ammo = 0
		"def_80": # Cursed Obsidian Scarab: +6 Max Life, -100 XP
			increase_max_life(6)
			xp = maxi(0, xp - 100)
		"def_81": # Pharaoh's Gold Mask: +200 Cash, +100 XP, -3 Max Life
			add_cash(200)
			add_xp(100)
			max_life = maxi(1, max_life - 3)
			life = mini(life, max_life)
		"def_82": # Amulet of Screaming Souls: +5 Max Ammo, -2 Max Life
			increase_max_ammo(5)
			max_life = maxi(1, max_life - 2)
			life = mini(life, max_life)
		"def_83": # Rusty Sewer Hook: +3 Max Life, -20 Max Ammo
			increase_max_life(3)
			max_ammo = maxi(1, max_ammo - 20)
			ammo = mini(ammo, max_ammo)
		"def_84": # Coffin Nail Talisman: +5 Max Life, -100 Cash
			increase_max_life(5)
			cash = maxi(0, cash - 100)
		"def_85": # Ring of Withered Flesh: +5 Max Ammo, +100 XP, -4 Max Life
			increase_max_ammo(5)
			add_xp(100)
			max_life = maxi(1, max_life - 4)
			life = mini(life, max_life)
		"def_86": # Grave Soil Sachet: +4 Max Life, -50 XP
			increase_max_life(4)
			xp = maxi(0, xp - 50)
		"def_87": # Vampiric Cufflinks: +3 Max Life, drains 3 Health
			increase_max_life(3)
			take_damage(3)
		"def_88": # Shackles of Avarice: +500 Cash, -5 Max Life
			add_cash(500)
			max_life = maxi(1, max_life - 5)
			life = mini(life, max_life)
		"def_89": # Gothic Plague Mask: +4 Max Life, -10 Max Ammo
			increase_max_life(4)
			max_ammo = maxi(1, max_ammo - 10)
			ammo = mini(ammo, max_ammo)
		"def_90": # Cursed Blood Stone: +6 Max Life, takes 5 Health
			increase_max_life(6)
			take_damage(5)
		# OP / Broken items on-pickup
		"def_91": # Godfather's Titanium Fedora: +10 Max Life
			increase_max_life(10)
		"def_92": # Cheater's Kevlar Vest: +8 Max Life
			increase_max_life(8)
		"def_93": # Absolute Aegis Shield: +15 Max Life, +5 Max Ammo
			increase_max_life(15)
			increase_max_ammo(5)
		"def_94": # Luckiest Penny Ever: +250 Cash
			add_cash(250)
		"def_95": # Luciano's Iron Will: +12 Max Life, full restore
			increase_max_life(12)
			life = max_life
			ammo = max_ammo
		"def_96": # Bulletproof Tuxedo: +8 Max Life
			increase_max_life(8)
		"def_97": # Saint's Golden Halo: +10 Max Life
			increase_max_life(10)
		"def_98": # Miraculous Heart Pendant: +15 Max Life, +15 Max Ammo
			increase_max_life(15)
			increase_max_ammo(15)
		"def_99": # Lucifer's Crimson Cloak: +10 Max Life
			increase_max_life(10)
			
	stats_changed.emit()
	return true


func has_inventory_space(item_name: String) -> bool:
	## True if add_item would accept this item right now.
	if item_name in inventory:
		return true
	if item_name.begins_with("def_") or item_name == "DoomsdayMusicBox":
		return true
	if item_name in GameConfig.QUEST_ITEMS:
		return true
	return inventory.size() < GameConfig.INVENTORY_MAX_SLOTS


func remove_item(item_name: String) -> bool:
	var idx := inventory.find(item_name)
	if idx >= 0:
		inventory.remove_at(idx)
		stats_changed.emit()
		return true
	return false


func has_item(item_name: String) -> bool:
	return item_name in inventory


func add_ability(ability_id: String) -> void:
	if not ability_id in abilities:
		abilities.append(ability_id)
		stats_changed.emit()


func has_ability(ability_id: String) -> bool:
	return ability_id in abilities


func reset_stats() -> void:
	level = GameConfig.INITIAL_LEVEL
	xp = 0
	xp_to_next_level = GameConfig.INITIAL_XP_TO_NEXT_LEVEL
	max_life = GameConfig.INITIAL_MAX_LIFE
	life = max_life
	max_ammo = GameConfig.INITIAL_MAX_AMMO
	ammo = max_ammo
	cash = 0
	ticket_stubs = 0
	luck = 1
	red_orbs = 0
	walk_speed_level = 0
	inventory.clear()
	abilities.clear()
	has_flour_bag = false
	stats_changed.emit()


# ---------------------------------------------------------------------------
# Red Orbs
# ---------------------------------------------------------------------------

func add_red_orbs(amount: int) -> void:
	red_orbs += amount
	red_orbs_changed.emit(red_orbs)
	stats_changed.emit()


func spend_red_orbs(amount: int) -> bool:
	if red_orbs >= amount:
		red_orbs -= amount
		red_orbs_changed.emit(red_orbs)
		stats_changed.emit()
		return true
	return false


func can_afford(amount: int) -> bool:
	return red_orbs >= amount
