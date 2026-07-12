extends Node
## Listens to game signals and evaluates achievement conditions.
## Should be added as a child of AchievementManager or autoloaded separately.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	call_deferred("_connect_signals")


func _connect_signals() -> void:
	# StoryManager — flag_set
	var story_mgr = get_node_or_null("/root/StoryManager")
	if story_mgr and story_mgr.has_signal("flag_set"):
		story_mgr.flag_set.connect(_on_flag_set)

	# ParkRestorationManager — cat_rescued
	var park_mgr = get_node_or_null("/root/ParkRestorationManager")
	if park_mgr and park_mgr.has_signal("cat_rescued"):
		park_mgr.cat_rescued.connect(_on_cat_rescued)

	# RelationshipTracker — relationship_changed
	if RelationshipTracker.has_signal("relationship_changed"):
		RelationshipTracker.relationship_changed.connect(_on_relationship_changed)

	# SecretLocation discovery — listen via GameManager meta changes
	# Since there's no global signal for secrets, we connect to node_added
	# and bind to SecretLocation instances as they appear.
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	if node.has_signal("secret_discovered"):
		if not node.secret_discovered.is_connected(_on_secret_discovered):
			node.secret_discovered.connect(_on_secret_discovered)


# ---------------------------------------------------------------------------
# Signal Handlers
# ---------------------------------------------------------------------------

func _on_flag_set(flag_name: String) -> void:
	# Check all flag-type achievements
	for def in AchievementManager.definitions.values():
		if AchievementManager.is_unlocked(def.id):
			continue
		if def.condition_type == "flag" and def.condition_target == flag_name:
			AchievementManager.unlock_def(def.id)
		elif def.condition_type == "compound":
			AchievementManager.check_achievement(def.id)


func _on_cat_rescued(cat_id: String) -> void:
	# Update progress for count-based cat achievements
	var park_mgr = get_node_or_null("/root/ParkRestorationManager")
	if not park_mgr:
		return
	var cat_count: int = park_mgr.rescued_cats.size()

	for def in AchievementManager.definitions.values():
		if AchievementManager.is_unlocked(def.id):
			continue
		if def.category != "cat_rescue":
			continue
		if def.condition_type == "count" or def.condition_type == "threshold":
			if def.condition_target == "cats_rescued":
				AchievementManager.set_progress(def.id, cat_count)


func _on_relationship_changed(npc_id: String, new_value: int, _tier: String) -> void:
	# Check threshold-based relationship achievements
	for def in AchievementManager.definitions.values():
		if AchievementManager.is_unlocked(def.id):
			continue
		if def.category != "relationship":
			continue
		if def.condition_type == "threshold":
			if def.condition_target == "relationship_" + npc_id:
				if new_value >= def.condition_value:
					AchievementManager.unlock_def(def.id)
			elif def.condition_target == "relationship_any":
				if new_value >= def.condition_value:
					AchievementManager.unlock_def(def.id)
		elif def.condition_type == "flag":
			AchievementManager.check_achievement(def.id)
		elif def.condition_type == "compound":
			AchievementManager.check_achievement(def.id)


func _on_secret_discovered(location_id: String) -> void:
	# Track discovered secrets on GameManager meta
	var secrets: Array = []
	if GameManager.has_meta("discovered_secrets"):
		secrets = GameManager.get_meta("discovered_secrets")
	if location_id not in secrets:
		secrets.append(location_id)
		GameManager.set_meta("discovered_secrets", secrets)

	var secret_count: int = secrets.size()

	# Check exploration achievements
	for def in AchievementManager.definitions.values():
		if AchievementManager.is_unlocked(def.id):
			continue
		if def.category != "exploration":
			continue
		if def.condition_type == "flag" and def.condition_target == location_id:
			AchievementManager.unlock_def(def.id)
		elif def.condition_type == "count" and def.condition_target == "secrets_found":
			AchievementManager.set_progress(def.id, secret_count)
		elif def.condition_type == "threshold" and def.condition_target == "secrets_found":
			if secret_count >= def.condition_value:
				AchievementManager.unlock_def(def.id)
