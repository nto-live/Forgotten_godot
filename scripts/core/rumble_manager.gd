extends Node
## Manages controller vibration/rumble feedback for Xbox 360 (XInput) controllers.
## Provides preset rumble patterns for combat events.
## Autoload: RumbleManager

## Rumble intensity presets
const RUMBLE_LIGHT_WEAK := 0.3
const RUMBLE_MEDIUM_WEAK := 0.5
const RUMBLE_STRONG_WEAK := 0.8
const RUMBLE_LIGHT_STRONG := 0.2
const RUMBLE_MEDIUM_STRONG := 0.5
const RUMBLE_STRONG_STRONG := 0.8

## Whether rumble is enabled (can be toggled in settings)
var rumble_enabled := true


## Trigger a rumble on all connected controllers.
## weak_magnitude: low-frequency motor (0.0 - 1.0), subtle vibration
## strong_magnitude: high-frequency motor (0.0 - 1.0), heavy vibration
## duration: how long the rumble lasts in seconds
func rumble(weak_magnitude: float, strong_magnitude: float, duration: float) -> void:
	if not rumble_enabled:
		return
	# Apply to all connected joypads
	for device_id in Input.get_connected_joypads():
		Input.start_joy_vibration(device_id, weak_magnitude, strong_magnitude, duration)


## Stop all rumble immediately on all controllers.
func stop_rumble() -> void:
	for device_id in Input.get_connected_joypads():
		Input.stop_joy_vibration(device_id)


# --- Combat Rumble Presets ---

## Light rumble when a melee attack connects.
func rumble_melee_hit() -> void:
	rumble(RUMBLE_LIGHT_WEAK, 0.0, 0.1)


## Light rumble when firing a ranged projectile.
func rumble_ranged_fire() -> void:
	rumble(RUMBLE_LIGHT_WEAK, 0.0, 0.08)


## Strong rumble for Sonic Cry voice attack.
func rumble_sonic_cry() -> void:
	rumble(RUMBLE_STRONG_WEAK, RUMBLE_MEDIUM_STRONG, 0.2)


## Medium rumble for Operatic Scream voice attack.
func rumble_operatic_scream() -> void:
	rumble(RUMBLE_MEDIUM_WEAK, 0.0, 0.15)


## Strong rumble when the player takes damage.
func rumble_damage_taken() -> void:
	rumble(0.0, RUMBLE_STRONG_STRONG, 0.25)


## Light rumble for backdash.
func rumble_backdash() -> void:
	rumble(RUMBLE_LIGHT_WEAK, 0.0, 0.1)
