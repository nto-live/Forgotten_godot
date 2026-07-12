class_name EnemyLootDropper
extends RefCounted
## Utility component that handles Red Orb drops when enemies are defeated.
## Called from EnemyBase.die() to spawn pickups at the death position.

## Spawns Red Orb pickups at the given position based on enemy tier and player luck.
static func drop_red_orbs(death_position: Vector2, difficulty_tier: int, scene_tree: SceneTree) -> void:
	var luck := _get_player_luck()
	var _LuckSystem = preload("res://scripts/core/luck_system.gd")
	var quality = _LuckSystem.roll_loot_quality(luck)
	var amount = (difficulty_tier * 2) + quality * 2
	amount = maxi(1, amount)

	for i in amount:
		var pickup := _create_red_orb_pickup()
		# Slight random offset (±8px) so orbs don't stack perfectly
		var offset := Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0))
		pickup.global_position = death_position + offset
		pickup.amount = 1
		scene_tree.current_scene.call_deferred("add_child", pickup)


## Creates a RedOrbPickup node — purely cosmetic blood splatter, no player interaction.
static func _create_red_orb_pickup() -> Area2D:
	var pickup := Area2D.new()
	pickup.set_script(load("res://scripts/overworld/red_orb_pickup.gd"))
	pickup.collision_layer = 0
	pickup.collision_mask = 0

	# Add a simple visual sprite (small red circle — blood splatter)
	var sprite := Sprite2D.new()
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
	for x in 8:
		for y in 8:
			var dist := Vector2(x - 3.5, y - 3.5).length()
			if dist <= 3.5:
				img.set_pixel(x, y, Color(0.9, 0.15, 0.1, 0.9))
			else:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	sprite.texture = ImageTexture.create_from_image(img)
	pickup.add_child(sprite)

	return pickup


static func _get_player_luck() -> int:
	var stats = GameManager.player_stats if GameManager else null
	if stats and "luck" in stats:
		return stats.luck
	return 1
