class_name AchievementDefinition
extends Resource
## Data resource defining a single achievement.

## Unique identifier for this achievement.
@export var id: String

## Display title shown in UI.
@export var title: String

## Description of how to unlock this achievement.
@export var description: String

## Icon displayed in notifications and menu.
@export var icon: Texture2D

## Category for filtering: "story", "exploration", "relationship", "cat_rescue"
@export var category: String

## How the condition is evaluated: "flag", "count", "threshold", "compound"
@export var condition_type: String

## The target to check (flag name, stat name, etc.)
@export var condition_target: String

## Target value for count/threshold conditions.
@export var condition_value: int

## If true, achievement is hidden until unlocked.
@export var is_hidden: bool = false

## Red orbs rewarded on unlock.
@export var reward_red_orbs: int = 0
