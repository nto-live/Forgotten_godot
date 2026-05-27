# scripts/npc/npc_appearance.gd
# NPCAppearance — A Node2D that procedurally draws a unique human figure
# using colored rectangles arranged in a pixel-art style.
# Body type, skin tone, hair style/color, outfit, and accessories are
# all seeded from the parent NPC's npc_id so the look is deterministic.
class_name NPCAppearance
extends Node2D

## The seed used to determine the appearance. Set this to hash(npc_id).
var appearance_seed: int = 0

## Override color for role-specific tints (applied to outfit only, not skin/hair).
var role_tint: Color = Color.WHITE

## Whether this NPC is shattered (show rubble instead).
var is_shattered: bool = false

# ─── Appearance data (computed once from seed) ───────────────────────────────
var _skin_color: Color
var _hair_color: Color
var _outfit_top_color: Color
var _outfit_bottom_color: Color
var _body_type: int        # 0=average, 1=slim, 2=stocky, 3=tall
var _hair_style: int       # 0=short, 1=long, 2=bun, 3=bald, 4=mohawk, 5=curly
var _accessory: int        # 0=none, 1=hat, 2=glasses, 3=beard, 4=cap, 5=hood
var _has_accessory: bool
var _gender_build: int     # 0=masc, 1=femme (affects shoulder/hip width)


var _computed := false

func _ready() -> void:
	# Don't compute here — seed may be set after _ready() via set().
	# _compute_appearance() is called lazily on first _draw().
	pass


## Call this after setting appearance_seed to regenerate.
func apply_seed(seed_val: int) -> void:
	appearance_seed = seed_val
	_computed = false
	queue_redraw()


## Switches to rubble mode.
func shatter() -> void:
	is_shattered = true
	queue_redraw()


func _compute_appearance() -> void:
	_computed = true
	var rng := RandomNumberGenerator.new()
	rng.seed = appearance_seed

	# ── Skin tones (diverse, warm/cool range) ──────────────────────────────
	var skin_tones := [
		Color(1.0,  0.85, 0.72),   # fair
		Color(0.97, 0.75, 0.60),   # light tan
		Color(0.87, 0.65, 0.44),   # medium
		Color(0.72, 0.50, 0.30),   # olive
		Color(0.60, 0.38, 0.22),   # brown
		Color(0.42, 0.26, 0.14),   # dark brown
		Color(0.25, 0.16, 0.08),   # deep
		Color(0.92, 0.80, 0.70),   # rosy fair
	]
	_skin_color = skin_tones[rng.randi() % skin_tones.size()]

	# ── Hair colors ────────────────────────────────────────────────────────
	var hair_colors := [
		Color(0.10, 0.07, 0.04),   # jet black
		Color(0.30, 0.18, 0.08),   # dark brown
		Color(0.60, 0.38, 0.15),   # medium brown
		Color(0.85, 0.65, 0.30),   # dirty blonde
		Color(1.0,  0.90, 0.50),   # golden blonde
		Color(0.80, 0.28, 0.10),   # auburn/red
		Color(0.95, 0.40, 0.20),   # bright red
		Color(0.85, 0.85, 0.85),   # grey
		Color(1.0,  1.0,  1.0),    # white
		Color(0.20, 0.20, 0.80),   # dyed blue
		Color(0.80, 0.10, 0.60),   # dyed purple/pink
		Color(0.10, 0.60, 0.20),   # dyed green
	]
	_hair_color = hair_colors[rng.randi() % hair_colors.size()]

	# ── Outfit colors (top) ────────────────────────────────────────────────
	var outfit_colors := [
		Color(0.15, 0.25, 0.55),   # navy
		Color(0.55, 0.10, 0.10),   # deep red
		Color(0.20, 0.45, 0.20),   # forest green
		Color(0.60, 0.45, 0.10),   # mustard/khaki
		Color(0.35, 0.10, 0.45),   # dark purple
		Color(0.65, 0.65, 0.65),   # light grey
		Color(0.20, 0.20, 0.20),   # charcoal
		Color(0.85, 0.70, 0.40),   # tan/beige
		Color(0.10, 0.45, 0.55),   # teal
		Color(0.75, 0.35, 0.10),   # burnt orange
		Color(0.80, 0.80, 0.90),   # light blue/white shirt
		Color(0.50, 0.30, 0.20),   # leather brown
	]
	_outfit_top_color = outfit_colors[rng.randi() % outfit_colors.size()]
	_outfit_bottom_color = outfit_colors[rng.randi() % outfit_colors.size()]

	# ── Body type ──────────────────────────────────────────────────────────
	_body_type = rng.randi() % 4      # 0=average, 1=slim, 2=stocky, 3=tall
	_gender_build = rng.randi() % 2   # 0=masc, 1=femme

	# ── Hair style ─────────────────────────────────────────────────────────
	_hair_style = rng.randi() % 6     # 0=short, 1=long, 2=bun, 3=bald, 4=mohawk, 5=curly

	# ── Accessory ──────────────────────────────────────────────────────────
	_has_accessory = rng.randf() < 0.55   # 55% chance of accessory
	_accessory = rng.randi() % 6          # 0=none, 1=hat, 2=glasses, 3=beard, 4=cap, 5=hood


func _draw() -> void:
	if not _computed:
		_compute_appearance()
	if is_shattered:
		_draw_rubble()
		return
	_draw_character()


func _draw_character() -> void:
	# All coordinates are pixel offsets from this node's position (centred horizontally).
	# The character is drawn in a ~10x20 pixel space, scaled up for visibility.
	var scale_f := 2.0
	var ox := -5.0 * scale_f  # left edge of the character

	# ── Determine body dimensions from body_type ───────────────────────────
	var body_w: float  # torso width in pixels (pre-scale)
	var body_h: float  # torso height
	var leg_h: float
	var head_size: float

	match _body_type:
		0:  # average
			body_w = 4.0; body_h = 6.0; leg_h = 5.0; head_size = 4.0
		1:  # slim
			body_w = 3.0; body_h = 6.0; leg_h = 6.0; head_size = 3.0
		2:  # stocky
			body_w = 5.0; body_h = 5.0; leg_h = 4.0; head_size = 4.0
		3:  # tall
			body_w = 3.0; body_h = 7.0; leg_h = 7.0; head_size = 3.0
		_:
			body_w = 4.0; body_h = 6.0; leg_h = 5.0; head_size = 4.0

	# Femme build has slightly narrower shoulders and wider hips (just visual tweak)
	var shoulder_w := body_w
	var hip_w := body_w
	if _gender_build == 1:  # femme
		shoulder_w = body_w - 1.0
		hip_w = body_w + 1.0

	# ── Apply role tint to outfit ──────────────────────────────────────────
	var top_col := _outfit_top_color * role_tint
	var bot_col := _outfit_bottom_color

	# ── Layout (from bottom up) ────────────────────────────────────────────
	var total_h := head_size + body_h + leg_h
	var base_y := total_h * scale_f * 0.5   # centre vertically

	# Legs (drawn as two separate rectangles for visual split)
	var leg_y := base_y - leg_h * scale_f
	var half_leg_w := (hip_w * 0.5 - 0.5) * scale_f
	# Left leg
	draw_rect(Rect2(ox, leg_y, half_leg_w, leg_h * scale_f), bot_col)
	# Right leg
	draw_rect(Rect2(ox + (hip_w * 0.5 + 0.5) * scale_f, leg_y, half_leg_w, leg_h * scale_f), bot_col)

	# Torso
	var torso_y := leg_y - body_h * scale_f
	var torso_x := ox + (body_w - shoulder_w) * 0.5 * scale_f
	draw_rect(Rect2(torso_x, torso_y, shoulder_w * scale_f, body_h * scale_f), top_col)

	# Head
	var head_y := torso_y - head_size * scale_f
	var head_x := ox + (body_w - head_size) * 0.5 * scale_f
	draw_rect(Rect2(head_x, head_y, head_size * scale_f, head_size * scale_f), _skin_color)

	# Eyes (two small dark pixels)
	var eye_y := head_y + 1.5 * scale_f
	var eye_col := Color(0.1, 0.1, 0.1)
	draw_rect(Rect2(head_x + 0.5 * scale_f, eye_y, 0.5 * scale_f, 0.5 * scale_f), eye_col)
	draw_rect(Rect2(head_x + (head_size - 1.0) * scale_f, eye_y, 0.5 * scale_f, 0.5 * scale_f), eye_col)

	# ── Hair ───────────────────────────────────────────────────────────────
	_draw_hair(head_x, head_y, head_size, scale_f)

	# ── Accessory ──────────────────────────────────────────────────────────
	if _has_accessory:
		_draw_accessory(head_x, head_y, head_size, scale_f, top_col)


func _draw_hair(head_x: float, head_y: float, head_size: float, s: float) -> void:
	match _hair_style:
		0:  # short — thin cap on top
			draw_rect(Rect2(head_x, head_y, head_size * s, s), _hair_color)
		1:  # long — sides and top flow down
			draw_rect(Rect2(head_x, head_y, head_size * s, s), _hair_color)
			draw_rect(Rect2(head_x - s, head_y, s, head_size * s), _hair_color)         # left side
			draw_rect(Rect2(head_x + head_size * s, head_y, s, head_size * s), _hair_color) # right side
		2:  # bun — top cap plus small bun dot
			draw_rect(Rect2(head_x, head_y, head_size * s, s), _hair_color)
			draw_rect(Rect2(head_x + head_size * s * 0.5 - s * 0.5, head_y - s, s, s), _hair_color)
		3:  # bald — no hair
			pass
		4:  # mohawk — thin strip on top
			draw_rect(Rect2(head_x + (head_size * 0.5 - 0.5) * s, head_y - s, s, s * 2), _hair_color)
		5:  # curly — wider fluffy cap
			draw_rect(Rect2(head_x - s * 0.5, head_y, (head_size + 1) * s, s * 1.5), _hair_color)


func _draw_accessory(head_x: float, head_y: float, head_size: float, s: float, outfit_col: Color) -> void:
	match _accessory:
		0:  # none (even if _has_accessory, roll for none)
			pass
		1:  # hat — wide brim above head
			draw_rect(Rect2(head_x - s, head_y - s * 2, (head_size + 2) * s, s), outfit_col)   # brim
			draw_rect(Rect2(head_x, head_y - s * 2, head_size * s, s), Color(0.2, 0.1, 0.05))  # crown
		2:  # glasses — two small rectangles over eye area
			var glass_y := head_y + 1.5 * s
			var glass_col := Color(0.3, 0.3, 0.3)
			draw_rect(Rect2(head_x + 0.5 * s, glass_y - 0.5 * s, s * 1.5, s * 1.5), glass_col)
			draw_rect(Rect2(head_x + (head_size - 2.0) * s, glass_y - 0.5 * s, s * 1.5, s * 1.5), glass_col)
		3:  # beard — lower face cover
			var beard_col := _hair_color.darkened(0.2)
			draw_rect(Rect2(head_x, head_y + (head_size - 1.5) * s, head_size * s, s * 1.5), beard_col)
		4:  # cap — flat-top cap
			draw_rect(Rect2(head_x - s * 0.5, head_y, (head_size + 1) * s, s), outfit_col)
			draw_rect(Rect2(head_x, head_y - s, head_size * s, s), outfit_col)
		5:  # hood — dark overlay on top and sides of head
			var hood_col := outfit_col.darkened(0.4)
			draw_rect(Rect2(head_x - s * 0.5, head_y, (head_size + 1) * s, head_size * s * 0.6), hood_col)
			draw_rect(Rect2(head_x, head_y - s, head_size * s, s), hood_col)


func _draw_rubble() -> void:
	# Flat pile of grey/brown chunks
	var rubble_col := Color(0.45, 0.40, 0.35)
	var rubble_dark := Color(0.30, 0.25, 0.20)
	draw_rect(Rect2(-10.0, -4.0, 20.0, 4.0), rubble_col)
	draw_rect(Rect2(-7.0,  -7.0, 14.0, 3.0), rubble_dark)
	draw_rect(Rect2(-4.0,  -9.0,  8.0, 2.0), rubble_col)
