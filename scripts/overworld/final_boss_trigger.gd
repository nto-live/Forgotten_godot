extends Area2D
## FinalBossTrigger — placed in the City overworld to start the Final Boss encounter.
## When the player enters this area, loads the Final Boss scene.

const FINAL_BOSS_SCENE := "res://scenes/bosses/final_boss_arena.tscn"

var _label: Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_create_indicator()


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	GameManager.change_scene(FINAL_BOSS_SCENE)


func _create_indicator() -> void:
	_label = Label.new()
	_label.text = "⚔ FINAL BOSS"
	_label.add_theme_font_size_override("font_size", 8)
	_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.3))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.position = Vector2(-30, -20)
	add_child(_label)
