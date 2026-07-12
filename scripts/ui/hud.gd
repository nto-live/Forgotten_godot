extends CanvasLayer
## In-game HUD showing health, ammo, XP, cash, and wave info.

@onready var health_label: Label = $MarginContainer/VBoxContainer/HealthLabel
@onready var ammo_label: Label = $MarginContainer/VBoxContainer/AmmoLabel
@onready var xp_label: Label = $MarginContainer/VBoxContainer/XPLabel
@onready var cash_label: Label = $MarginContainer/VBoxContainer/CashLabel
@onready var wave_label: Label = $MarginContainer/VBoxContainer/WaveLabel


func _process(_delta: float) -> void:
	var stats := GameManager.player_stats
	if not stats:
		return
	
	if health_label:
		health_label.text = "HP: %d/%d" % [stats.life, stats.max_life]
	if ammo_label:
		# Repurposed: ammo now represents singing energy charges
		ammo_label.text = "Voice: %d/%d" % [stats.ammo, stats.max_ammo]
	if xp_label:
		xp_label.text = "Lv%d  XP: %d/%d" % [stats.level, stats.xp, stats.xp_to_next_level]
	if cash_label:
		cash_label.text = "$%d" % stats.cash
	if wave_label:
		_update_wave_label()


func _update_wave_label() -> void:
	var level_node := get_tree().get_first_node_in_group("level")
	if level_node and level_node is LevelController:
		var lc: LevelController = level_node as LevelController
		if lc.is_cleared:
			wave_label.text = "CLEARED! → EXIT"
			wave_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.4))
		elif lc.current_wave_index >= 0:
			var total: int = lc.waves.size()
			var current: int = lc.current_wave_index + 1
			wave_label.text = "Wave %d/%d" % [current, total]
			wave_label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		else:
			wave_label.text = ""
	else:
		wave_label.text = ""
