extends CanvasLayer
## Inventory screen — displays player stats, items, and equipped weapon.
## Toggle with I key. Pauses the game while open.
## 8-bit styled full-screen overlay matching the game's NES aesthetic.

const BG_COLOR := Color(0.05, 0.05, 0.1, 0.95)
const BORDER_COLOR := Color(0.3, 0.3, 0.4)
const TITLE_COLOR := Color("#C8A832")  # Gold
const STAT_LABEL_COLOR := Color(0.7, 0.7, 0.8)
const STAT_VALUE_COLOR := Color.WHITE
const ITEM_COLOR := Color(0.9, 0.85, 0.6)
const ITEM_EMPTY_COLOR := Color(0.4, 0.4, 0.5)
const SEPARATOR_COLOR := Color(0.25, 0.25, 0.35)

const VIEWPORT_WIDTH := 320
const VIEWPORT_HEIGHT := 240
const TAB_NAMES := ["ITEMS", "ABILITIES"]

var _active := false
var _panel: Panel
var _title_label: Label
var _stats_container: VBoxContainer
var _items_container: VBoxContainer
var _close_hint: Label
var _current_tab := 0


func _ready() -> void:
	layer = 95
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		if _active:
			close_inventory()
		else:
			open_inventory()
		get_viewport().set_input_as_handled()
	
	# Tab switching while inventory is open
	if _active:
		if event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
			_current_tab = 1 - _current_tab
			_refresh_display()
			get_viewport().set_input_as_handled()
			return
	
	# Block all other input while inventory is open
	if _active and event is InputEventKey and event.pressed:
		if not event.is_action("inventory"):
			get_viewport().set_input_as_handled()


func open_inventory() -> void:
	_active = true
	_panel.visible = true
	_refresh_display()
	get_tree().paused = true


func close_inventory() -> void:
	_active = false
	_panel.visible = false
	get_tree().paused = false


func _refresh_display() -> void:
	var stats = GameManager.player_stats
	if not stats:
		return
	
	# Update title to show current tab with navigation arrows
	_title_label.text = "◀ %s ▶" % TAB_NAMES[_current_tab]
	
	# Clear previous content
	for child in _stats_container.get_children():
		child.queue_free()
	for child in _items_container.get_children():
		child.queue_free()
	
	if _current_tab == 0:
		# --- Stats Section ---
		_add_stat_row("LEVEL", str(stats.level))
		_add_stat_row("LIFE", "%d / %d" % [stats.life, stats.max_life])
		_add_stat_row("AMMO", "%d / %d" % [stats.ammo, stats.max_ammo])
		_add_stat_row("XP", "%d / %d" % [stats.xp, stats.xp_to_next_level])
		_add_stat_row("CASH", "$%d" % stats.cash)
		
		# Separator
		_add_separator(_stats_container)
		
		# Equipped weapon
		var weapon := "Brass Knuckles"
		if stats.has_item("MachineGun"):
			weapon = "Machine Gun"
		elif stats.has_item("RocketLauncher"):
			weapon = "Rocket Launcher"
		elif stats.has_item("Cane"):
			weapon = "Cane"
		elif stats.has_item("Blackjack"):
			weapon = "Blackjack"
		_add_stat_row("WEAPON", weapon)
		
		# --- Items Section ---
		var items_title := Label.new()
		items_title.text = "-- ITEMS --"
		items_title.add_theme_color_override("font_color", TITLE_COLOR)
		items_title.add_theme_font_size_override("font_size", 8)
		items_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_items_container.add_child(items_title)
		
		if stats.inventory.is_empty():
			var empty_label := Label.new()
			empty_label.text = "  (empty)"
			empty_label.add_theme_color_override("font_color", ITEM_EMPTY_COLOR)
			empty_label.add_theme_font_size_override("font_size", 8)
			_items_container.add_child(empty_label)
		else:
			for item_name in stats.inventory:
				var item_label := Label.new()
				item_label.text = "  %s" % _format_item_name(item_name)
				item_label.add_theme_color_override("font_color", ITEM_COLOR)
				item_label.add_theme_font_size_override("font_size", 8)
				_items_container.add_child(item_label)
	elif _current_tab == 1:
		_refresh_abilities_tab()


func _refresh_abilities_tab() -> void:
	var stats = GameManager.player_stats
	if not stats:
		return

	# Title in items container (right column) — same pattern as items tab
	var abilities_title := Label.new()
	abilities_title.text = "-- ABILITIES --"
	abilities_title.add_theme_color_override("font_color", TITLE_COLOR)
	abilities_title.add_theme_font_size_override("font_size", 8)
	abilities_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_items_container.add_child(abilities_title)

	# ScrollContainer for all unlocked abilities
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_items_container.add_child(scroll)
	
	var scroll_vbox := VBoxContainer.new()
	scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_vbox.add_theme_constant_override("separation", 2)
	scroll.add_child(scroll_vbox)

	# Check for acquired abilities
	var has_any_ability := false

	if stats.has_item("DoubleJump"):
		has_any_ability = true
		var ability_label := Label.new()
		ability_label.text = "✦ Double Jump [Athletic]"
		ability_label.add_theme_color_override("font_color", ITEM_COLOR)
		ability_label.add_theme_font_size_override("font_size", 8)
		scroll_vbox.add_child(ability_label)

		var desc_label := Label.new()
		desc_label.text = "   Jump again while airborne"
		desc_label.add_theme_color_override("font_color", STAT_LABEL_COLOR)
		desc_label.add_theme_font_size_override("font_size", 7)
		scroll_vbox.add_child(desc_label)

	# Populate collected overworld abilities
	if stats.get("abilities") and not stats.abilities.is_empty():
		has_any_ability = true
		for ab_id in stats.abilities:
			var info := _get_ability_info(ab_id)
			var color := _get_discipline_color(info.get("discipline", ""))
			
			var ability_label := Label.new()
			ability_label.text = "✦ %s [%s]" % [info.get("name", "Unknown"), info.get("discipline", "")]
			ability_label.add_theme_color_override("font_color", color)
			ability_label.add_theme_font_size_override("font_size", 8)
			scroll_vbox.add_child(ability_label)

			var effect_label := Label.new()
			effect_label.text = "   %s: %s" % [info.get("effect", ""), info.get("desc", "")]
			effect_label.add_theme_color_override("font_color", STAT_LABEL_COLOR)
			effect_label.add_theme_font_size_override("font_size", 7)
			effect_label.autowrap_mode = TextServer.AUTOWRAP_WORD
			scroll_vbox.add_child(effect_label)

	if not has_any_ability:
		var empty_label := Label.new()
		empty_label.text = "  (none acquired)"
		empty_label.add_theme_color_override("font_color", ITEM_EMPTY_COLOR)
		empty_label.add_theme_font_size_override("font_size", 8)
		scroll_vbox.add_child(empty_label)


func _get_discipline_color(disp: String) -> Color:
	match disp:
		"Mobster Cunning": return Color.from_string("#FF3333", Color.RED)
		"Athletic Prowess": return Color.from_string("#33FF33", Color.GREEN)
		"Iron Will": return Color.from_string("#3377FF", Color.BLUE)
		"Street Smart": return Color.from_string("#FFE700", Color.YELLOW)
		"Operatic Harmony": return Color.from_string("#CC33FF", Color.PURPLE)
		_: return ITEM_COLOR


func _get_ability_info(ability_id: String) -> Dictionary:
	var idx = int(ability_id.replace("ability_", "")) - 1
	var list := _get_all_abilities_static_info()
	if idx >= 0 and idx < list.size():
		return list[idx]
	return {"name": "Unknown", "discipline": "Universal", "effect": "", "desc": ""}


func _get_all_abilities_static_info() -> Array:
	return [
		# Category 1: Mobster Cunning
		{"name": "Brass Knuckle Polish", "discipline": "Mobster Cunning", "effect": "+10% Melee Speed", "desc": "Keeps your brass knuckles friction-free and lightning-fast."},
		{"name": "Weighted Handwraps", "discipline": "Mobster Cunning", "effect": "+1 Melee Damage", "desc": "Adds lead weights to your gloves for bone-shattering strikes."},
		{"name": "Street-Fighter Stance", "discipline": "Mobster Cunning", "effect": "+15% Melee Knockback", "desc": "A low, balanced stance that leverages your body weight."},
		{"name": "Cheap Shot", "discipline": "Mobster Cunning", "effect": "+20% Backstab Damage", "desc": "Deals extra damage when striking enemies from behind."},
		{"name": "Sucker Punch", "discipline": "Mobster Cunning", "effect": "10% Stun Chance", "desc": "Melee hits have a chance to briefly daze standard opponents."},
		{"name": "Lead Blackjack", "discipline": "Mobster Cunning", "effect": "+1 Melee Range", "desc": "Extends the reach of your close-range blackjack sweeps."},
		{"name": "Shakedown Reflex", "discipline": "Mobster Cunning", "effect": "+15% Attack Recovery", "desc": "Allows you to block or dash sooner after swinging a weapon."},
		{"name": "Intimidating Stare", "discipline": "Mobster Cunning", "effect": "-10% Enemy Defense", "desc": "Weakens adjacent enemies' armor with a menacing look."},
		{"name": "Brawler's Counter", "discipline": "Mobster Cunning", "effect": "+20% Counter Damage", "desc": "Boosts damage dealt immediately after taking a hit."},
		{"name": "Iron Fists", "discipline": "Mobster Cunning", "effect": "+1 Melee Damage", "desc": "Hardens your hands to act like solid blocks of iron."},
		{"name": "Alleyway Sweep", "discipline": "Mobster Cunning", "effect": "+20% Crouching Damage", "desc": "Increases the effectiveness of low-profile sweeps."},
		{"name": "Gut Punch", "discipline": "Mobster Cunning", "effect": "-20% Enemy Knockback Resist", "desc": "Makes heavy enemies much easier to push off platform edges."},
		{"name": "Switchblade Flick", "discipline": "Mobster Cunning", "effect": "+10% Critical Chance", "desc": "Striking weakpoints deals double damage."},
		{"name": "Heavy Blackjack", "discipline": "Mobster Cunning", "effect": "+2 Melee Damage", "desc": "A reinforced baton that crushes enemy skulls."},
		{"name": "Furious Flurry", "discipline": "Mobster Cunning", "effect": "+15% Melee Speed", "desc": "Unleash quick strikes in rapid succession."},
		{"name": "Mean Street Sweep", "discipline": "Mobster Cunning", "effect": "+20% Low Attack Range", "desc": "Crouching strikes extend further along the ground."},
		{"name": "Brass Knuckle Spike", "discipline": "Mobster Cunning", "effect": "+15% Critical Damage", "desc": "Spiked rings that shred enemy defenses."},
		{"name": "Underboss Grasp", "discipline": "Mobster Cunning", "effect": "+25% Weapon Knockback", "desc": "Restores absolute control over crowd density."},
		{"name": "Cruel Intention", "discipline": "Mobster Cunning", "effect": "+15% Damage vs. Slowed", "desc": "Deal extra damage to frozen or slowed targets."},
		{"name": "Vendetta Focus", "discipline": "Mobster Cunning", "effect": "+30% Damage vs. Bosses", "desc": "Channels your pure hatred into rival gang leaders."},

		# Category 2: Athletic Prowess
		{"name": "Asphalt Sprint", "discipline": "Athletic Prowess", "effect": "+10% Movement Speed", "desc": "Light running form tailored for hard city pavement."},
		{"name": "High-Top Spring", "discipline": "Athletic Prowess", "effect": "+10% Jump Height", "desc": "Springy athletic sneakers that add height to your hops."},
		{"name": "Cathedral Climb", "discipline": "Athletic Prowess", "effect": "+25% Ladder Speed", "desc": "Muscle memory that speeds up vertical ladder climbing."},
		{"name": "Featherweight Step", "discipline": "Athletic Prowess", "effect": "-50% Fall Damage", "desc": "Softens impact when landing from extreme heights."},
		{"name": "Backdash Breeze", "discipline": "Athletic Prowess", "effect": "+20% Backdash Distance", "desc": "A quick, elongated defensive retreat."},
		{"name": "Aero Glide", "discipline": "Athletic Prowess", "effect": "+15% Airborne Control", "desc": "Allows finer horizontal adjustments while falling."},
		{"name": "Ledge Grabber", "discipline": "Athletic Prowess", "effect": "Auto Ledge Recover", "desc": "Allows climbing up platform edges seamlessly."},
		{"name": "Sprint-Jump Momentum", "discipline": "Athletic Prowess", "effect": "+15% Jump Distance", "desc": "Carry forward speed into long-distance leaps."},
		{"name": "Quick Step", "discipline": "Athletic Prowess", "effect": "+10% Move Speed", "desc": "A fast, light stride that keeps you out of harm's way."},
		{"name": "Lightfoot Dash", "discipline": "Athletic Prowess", "effect": "-0.2s Backdash Cooldown", "desc": "Reduces recovery time between quick backdashes."},
		{"name": "Wall Push", "discipline": "Athletic Prowess", "effect": "Wall Jump Unlocked", "desc": "Jump against vertical walls to bounce upward."},
		{"name": "Rooftop Leaper", "discipline": "Athletic Prowess", "effect": "+15% Jump Height", "desc": "Master the art of scaling high tenement ledges."},
		{"name": "Slippery Escape", "discipline": "Athletic Prowess", "effect": "+5 Backdash I-Frames", "desc": "Increases invincibility frames during a dash."},
		{"name": "Double Jump Booster", "discipline": "Athletic Prowess", "effect": "+15% Double Jump Height", "desc": "Adds extra thrust to your mid-air jump."},
		{"name": "Black Ice Traveler", "discipline": "Athletic Prowess", "effect": "Ice Traction", "desc": "Prevents slipping on black ice switchbacks."},
		{"name": "Gravity Defier", "discipline": "Athletic Prowess", "effect": "-10% Gravity Weight", "desc": "Float slightly longer during vertical jumps."},
		{"name": "Transit Hustle", "discipline": "Athletic Prowess", "effect": "+15% Move Speed", "desc": "A frantic sprint modeled after busy subway commuters."},
		{"name": "Lithe Silhouette", "discipline": "Athletic Prowess", "effect": "+10% Crouch Move Speed", "desc": "Allows moving faster while ducking low."},
		{"name": "Air Dash", "discipline": "Athletic Prowess", "effect": "Air Dash Unlocked", "desc": "Perform a single quick dash mid-air."},
		{"name": "Infinite Wings", "discipline": "Athletic Prowess", "effect": "+20% Flight Control", "desc": "Maximum agility during airborne combat maneuvers."},

		# Category 3: Iron Will
		{"name": "Thick Overcoat", "discipline": "Iron Will", "effect": "+1 MAX_LIFE", "desc": "A heavy wool coat that absorbs minor bullet grazing."},
		{"name": "Tuxedo Lining", "discipline": "Iron Will", "effect": "+5% Defense", "desc": "Kevlar-reinforced lining inside your tailored suit."},
		{"name": "Street Tonic", "discipline": "Iron Will", "effect": "+2 HEAL from Pickups", "desc": "Makes standard health bottles and food heal for more."},
		{"name": "Adrenaline Rush", "discipline": "Iron Will", "effect": "+20% Speed at Low HP", "desc": "Boosts movement speed when health drops below 3."},
		{"name": "Tenacity", "discipline": "Iron Will", "effect": "+0.3s Hurt Invincibility", "desc": "Increases recovery time after taking damage."},
		{"name": "Endure Pain", "discipline": "Iron Will", "effect": "-15% Damage Taken", "desc": "Mind over matter — shrug off heavy impacts."},
		{"name": "Steel Plate", "discipline": "Iron Will", "effect": "+2 MAX_LIFE", "desc": "A concealed metal plate protecting your chest."},
		{"name": "Regenerator", "discipline": "Iron Will", "effect": "1 HP/10s Regen", "desc": "Slowly regenerates lost health over time."},
		{"name": "Sober Focus", "discipline": "Iron Will", "effect": "+10% Knockback Resist", "desc": "Keeps you firmly planted on your feet."},
		{"name": "Second Wind", "discipline": "Iron Will", "effect": "Revive at 1 HP (1/Run)", "desc": "Prevents fatal damage once per level loading."},
		{"name": "Vigor", "discipline": "Iron Will", "effect": "+1 MAX_LIFE", "desc": "Pure cardiovascular conditioning from chasing rivals."},
		{"name": "Hardened Shell", "discipline": "Iron Will", "effect": "-10% Stun Duration", "desc": "Shake off enemy daze attacks almost instantly."},
		{"name": "Healthy Appetite", "discipline": "Iron Will", "effect": "+50% Food Heal", "desc": "Doubles the health gained from eating overworld treats."},
		{"name": "Solid Bone", "discipline": "Iron Will", "effect": "-30% Explosion Damage", "desc": "Thick skeletal structure absorbs shockwaves."},
		{"name": "Will to Survive", "discipline": "Iron Will", "effect": "+3 MAX_LIFE", "desc": "An ironclad refusal to let the city drag you down."},
		{"name": "Rejuvenating Sleep", "discipline": "Iron Will", "effect": "Full Heal on Screen Change", "desc": "Restores minor scrapes when moving between screens."},
		{"name": "Stone Guardian", "discipline": "Iron Will", "effect": "+15% Defense", "desc": "Stand tall like a cathedral gargoyle."},
		{"name": "Toxic Immunity", "discipline": "Iron Will", "effect": "Sewer Water Immunity", "desc": "Prevents damage from standing in green sewer pools."},
		{"name": "Unstoppable Force", "discipline": "Iron Will", "effect": "No Knockback taken", "desc": "Fully immunizes Charlie against being pushed by attacks."},
		{"name": "Immortal Mobster", "discipline": "Iron Will", "effect": "+5 MAX_LIFE", "desc": "The ultimate testament to your absolute dominance."},

		# Category 4: Street Smart
		{"name": "Penny Pincher", "discipline": "Street Smart", "effect": "+1 Cash from Coins", "desc": "Never leave a single copper behind in the gutter."},
		{"name": "Street Scholar", "discipline": "Street Smart", "effect": "+10% XP Gain", "desc": "Learn valuable lessons from every street fight."},
		{"name": "Tuba Kid's Bargain", "discipline": "Street Smart", "effect": "15% Shop Discount", "desc": "A professional courtesy discount from local merchants."},
		{"name": "Magnetized Pocket", "discipline": "Street Smart", "effect": "+50% Pull Radius", "desc": "Draws coins and health bottles from much further away."},
		{"name": "Finder's Luck", "discipline": "Street Smart", "effect": "+10% Item Drop Rate", "desc": "Defeated enemies are more likely to drop ammo/health."},
		{"name": "High Roller", "discipline": "Street Smart", "effect": "+20% Cash from Bags", "desc": "Always find a few extra bills stuffed in cash bags."},
		{"name": "Smart Spending", "discipline": "Street Smart", "effect": "-20% Ticket Cost", "desc": "Save precious ticket stubs during black market deals."},
		{"name": "Syndicate Tax", "discipline": "Street Smart", "effect": "+2 Cash per Kill", "desc": "Passively siphon funds from defeated gang lackeys."},
		{"name": "Wisdom of the Streets", "discipline": "Street Smart", "effect": "+15% XP Gain", "desc": "Deep understanding of local neighborhood dynamics."},
		{"name": "Quick Recovery", "discipline": "Street Smart", "effect": "Auto Pull Speed x2", "desc": "Pulls collectibles toward you twice as fast."},
		{"name": "Pawn Shop Favor", "discipline": "Street Smart", "effect": "+25% Cash Payouts", "desc": "Get top dollar when trading rare artifacts."},
		{"name": "Lucky Find", "discipline": "Street Smart", "effect": "+5% Rare Drop Rate", "desc": "Increases chance of finding gold bars and heart containers."},
		{"name": "Fast Learner", "discipline": "Street Smart", "effect": "+20% XP Gain", "desc": "Absolute focus on mastering combat arts."},
		{"name": "Cash Flow", "discipline": "Street Smart", "effect": "+10% Cash from all sources", "desc": "Keep your cash flow smooth and uninterrupted."},
		{"name": "Bribe Fund", "discipline": "Street Smart", "effect": "-30% Level Gate requirements", "desc": "Reduces level caps needed to enter restricted POIs."},
		{"name": "Scavenger", "discipline": "Street Smart", "effect": "+5 Max Ammo Capacity", "desc": "Find extra space in your pockets for ammunition."},
		{"name": "Golden Touch", "discipline": "Street Smart", "effect": "+5 Cash from all Coins", "desc": "Turns every copper coin into a small gold payout."},
		{"name": "Master Collector", "discipline": "Street Smart", "effect": "+100% Pull Radius", "desc": "Items fly directly into your pockets from across the screen."},
		{"name": "Godfather's Treasury", "discipline": "Street Smart", "effect": "+500 Cash on Collection", "desc": "Direct payout from the family syndicate vault."},
		{"name": "Emperor of the City", "discipline": "Street Smart", "effect": "+50% XP, +50% Cash", "desc": "The ultimate reward for securing complete control."},

		# Category 5: Operatic Harmony
		{"name": "Vocal Warmup", "discipline": "Operatic Harmony", "effect": "-1s Sonic Cry Cooldown", "desc": "Gentle humming keeps your vocal cords loose."},
		{"name": "Scream Extension", "discipline": "Operatic Harmony", "effect": "-0.5s Scream Cooldown", "desc": "Helps you recover your breath quicker after shouting."},
		{"name": "Resonant Chamber", "discipline": "Operatic Harmony", "effect": "+10% Voice Range", "desc": "Projects your voice further across open platforms."},
		{"name": "Soprano Echo", "discipline": "Operatic Harmony", "effect": "+1 Voice Damage", "desc": "A high-pitched resonance that deals additional damage."},
		{"name": "Stunning Shiver", "discipline": "Operatic Harmony", "effect": "+0.2s Scream Stun", "desc": "Makes your Operatic Scream hold enemies in place longer."},
		{"name": "Deep Diaphragm", "discipline": "Operatic Harmony", "effect": "-2s Sonic Cry Cooldown", "desc": "Breathing techniques that allow powerful shouts sooner."},
		{"name": "Acoustic Shock", "discipline": "Operatic Harmony", "effect": "+20% Voice Knockback", "desc": "Maximizes displacement potential of your Sonic Cry."},
		{"name": "Tenor Blast", "discipline": "Operatic Harmony", "effect": "+2 Voice Damage", "desc": "A rich, chest-heavy tone that cracks concrete."},
		{"name": "Vocal Stamina", "discipline": "Operatic Harmony", "effect": "-15% Voice Cooldowns", "desc": "Sing and scream without straining your throat."},
		{"name": "Melodic Wave", "discipline": "Operatic Harmony", "effect": "Piercing Shouts", "desc": "Voice attacks pass through shield enforcers cleanly."},
		{"name": "Baritone Boom", "discipline": "Operatic Harmony", "effect": "+30% Voice Knockback", "desc": "Blows opponents away like a leaves in a hurricane."},
		{"name": "Operatic Crescendo", "discipline": "Operatic Harmony", "effect": "+3 Voice Damage", "desc": "Channels Maestro Velluto's teachings into pure force."},
		{"name": "Sonic Shield", "discipline": "Operatic Harmony", "effect": "Block bullets with Shouts", "desc": "Voice attacks destroy incoming enemy projectiles."},
		{"name": "Aria of Peace", "discipline": "Operatic Harmony", "effect": "Heal 1 HP on Sonic Cry", "desc": "The soothing melody restores minor physical wounds."},
		{"name": "Vibrato Pulse", "discipline": "Operatic Harmony", "effect": "+0.5s Scream Stun", "desc": "Keeps enemies trembling under sustained sonic pressure."},
		{"name": "Symphonic Blast", "discipline": "Operatic Harmony", "effect": "+120 XP (Large Vocal Burst)", "desc": "An earth-shattering high note of pure destructive power."},
		{"name": "Chorus of the Damned", "discipline": "Operatic Harmony", "effect": "Dual Shouts", "desc": "Sonic Cry automatically triggers an Operatic Scream."},
		{"name": "Echoing Void", "discipline": "Operatic Harmony", "effect": "-5s Sonic Cry Cooldown", "desc": "Dramatic reduction in primary voice ability wait times."},
		{"name": "Prima Donna", "discipline": "Operatic Harmony", "effect": "Double Voice Damage", "desc": "Elevates your vocal performances to godlike status."},
		{"name": "Grand Finale", "discipline": "Operatic Harmony", "effect": "Instant Voice Cooldowns", "desc": "Eliminates all wait times. Sing, scream, and rule!"}
	]


func _add_stat_row(label_text: String, value_text: String) -> void:
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	
	var label := Label.new()
	label.text = label_text + ":"
	label.add_theme_color_override("font_color", STAT_LABEL_COLOR)
	label.add_theme_font_size_override("font_size", 8)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	
	var value := Label.new()
	value.text = value_text
	value.add_theme_color_override("font_color", STAT_VALUE_COLOR)
	value.add_theme_font_size_override("font_size", 8)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value)
	
	_stats_container.add_child(row)


func _add_separator(container: VBoxContainer) -> void:
	var sep := ColorRect.new()
	sep.color = SEPARATOR_COLOR
	sep.custom_minimum_size = Vector2(0, 1)
	container.add_child(sep)


func _format_item_name(item_id: String) -> String:
	# Convert PascalCase/camelCase item IDs to readable names
	var result := ""
	for i in item_id.length():
		var c := item_id[i]
		if c == c.to_upper() and i > 0 and item_id[i - 1] != " ":
			result += " "
		result += c
	return result


func _build_ui() -> void:
	_panel = Panel.new()
	_panel.name = "InventoryPanel"
	_panel.position = Vector2(20, 16)
	_panel.size = Vector2(VIEWPORT_WIDTH - 40, VIEWPORT_HEIGHT - 32)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	var style := StyleBoxFlat.new()
	style.bg_color = BG_COLOR
	style.border_color = BORDER_COLOR
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.content_margin_left = 8.0
	style.content_margin_right = 8.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	_panel.add_theme_stylebox_override("panel", style)
	
	# Title
	_title_label = Label.new()
	_title_label.text = "INVENTORY"
	_title_label.position = Vector2(8, 6)
	_title_label.size = Vector2(VIEWPORT_WIDTH - 56, 14)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", TITLE_COLOR)
	_title_label.add_theme_font_size_override("font_size", 10)
	_panel.add_child(_title_label)
	
	# Stats section (left column)
	_stats_container = VBoxContainer.new()
	_stats_container.position = Vector2(8, 24)
	_stats_container.size = Vector2(120, 160)
	_stats_container.add_theme_constant_override("separation", 2)
	_panel.add_child(_stats_container)
	
	# Items section (right column)
	_items_container = VBoxContainer.new()
	_items_container.position = Vector2(140, 24)
	_items_container.size = Vector2(120, 160)
	_items_container.add_theme_constant_override("separation", 1)
	_panel.add_child(_items_container)
	
	# Close hint at bottom
	_close_hint = Label.new()
	_close_hint.text = "[I] Close"
	_close_hint.position = Vector2(8, VIEWPORT_HEIGHT - 48)
	_close_hint.size = Vector2(VIEWPORT_WIDTH - 56, 12)
	_close_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_close_hint.add_theme_color_override("font_color", STAT_LABEL_COLOR)
	_close_hint.add_theme_font_size_override("font_size", 8)
	_panel.add_child(_close_hint)
	
	add_child(_panel)
