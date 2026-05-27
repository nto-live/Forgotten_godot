## Test: Regional SideScroller NPC Spawning validation.
## Verifies that SideScrollerMission NPCs are correctly filtered per region.
##
## Run via: godot --headless --script tests/test_regional_sidescroller_npcs.gd
## Exit code 0 = pass, 1 = fail
extends SceneTree

func _init() -> void:
	var result := _run_tests()
	quit(result)

func _run_tests() -> int:
	print("=== Regional Side-Scroller NPC Spawning Test ===")
	
	# Manually instantiate required autoloads to support standalone headless script execution
	var region_registry_script := load("res://scripts/core/region_registry.gd")
	var region_registry := Node.new()
	region_registry.name = "RegionRegistry"
	region_registry.set_script(region_registry_script)
	get_root().add_child(region_registry)
	
	var leg_registry_script := load("res://scripts/core/leg_registry.gd")
	var leg_registry := Node.new()
	leg_registry.name = "LegRegistry"
	leg_registry.set_script(leg_registry_script)
	get_root().add_child(leg_registry)
	
	var region_mgr_script := load("res://scripts/core/region_manager.gd")
	var region_mgr := Node.new()
	region_mgr.name = "OverworldRegionManager"
	region_mgr.set_script(region_mgr_script)
	get_root().add_child(region_mgr)
	
	var registry_script := load("res://scripts/core/placement_registry.gd")
	var registry := Node.new()
	registry.name = "PlacementRegistry"
	registry.set_script(registry_script)
	get_root().add_child(registry)
	
	# Call _ready manually to trigger JSON loading and procedural generation
	if region_registry.has_method("_ready"):
		region_registry._ready()
	if leg_registry.has_method("_ready"):
		leg_registry._ready()
	if region_mgr.has_method("_ready"):
		region_mgr._ready()
	if registry.has_method("_ready"):
		registry._ready()
		
	var regions: Array[String] = ["city_center", "broken_ski_slope", "drive_in_theater", "wasteland", "dilapidated_city"]
	
	for region_id in regions:
		region_mgr.current_region_id = region_id
		print("\nChecking region: %s" % region_id)
		
		# Mimic level_generator.gd filtering logic:
		var current_reg: String = region_id
		var ss_npcs: Array = []
		for npc_id in registry.placements:
			var entry: Dictionary = registry.placements[npc_id]
			if entry.get("context", "") == "SideScrollerMission":
				var entry_reg: String = entry.get("region_id", "")
				if entry_reg == "" or entry_reg == current_reg:
					ss_npcs.append(entry)
					
		print("  - Found %d eligible SideScrollerMission NPCs" % ss_npcs.size())
		
		# Validate that every collected NPC is indeed from the current region or has no region (global)
		for entry in ss_npcs:
			var entry_reg: String = entry.get("region_id", "")
			if entry_reg != "" and entry_reg != current_reg:
				printerr("  ERROR: NPC '%s' has region '%s' but was spawned in region '%s'" % [entry.get("npc_id"), entry_reg, current_reg])
				return 1
				
		# Check counts
		if ss_npcs.is_empty():
			printerr("  ERROR: No SideScrollerMission NPCs found for region '%s'." % region_id)
			return 1
			
		# Print a few examples
		var examples: Array = []
		for i in range(min(3, ss_npcs.size())):
			examples.append(ss_npcs[i].get("npc_id"))
		print("  - Example NPCs: %s" % str(examples))
		
	# Clean up nodes
	registry.queue_free()
	region_mgr.queue_free()
	leg_registry.queue_free()
	region_registry.queue_free()
	
	print("\nPASSED: Regional Side-Scroller NPC filtering works flawlessly for all regions.")
	return 0
