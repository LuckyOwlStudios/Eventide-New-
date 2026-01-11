## A component that handles object health, damage, and death/destroy behavior.
class_name HealthComponent extends AttributableComponent

## Emitted when the object is healed/repaired
signal health_increased(amount: int)

## Emitted when the object is hurt/damaged
signal health_decreased(amount: int)

## Emitted when the health component reaches 0 health!
signal discard

## Emitted when immunity frames start
signal immunity_started

## Emitted when immunity frames end
signal immunity_ended

## The max health of this object
@export var invincible: bool = false
@export var base_max_health: float = 100.0
@export var base_health_regeneration: float = 0.0  # Base regen per second (normally 0)
@export_range(0.0, 1.0) var hurt_percentage: float = .25 # The percentage in which the object is considered very damaged. of max_health that can be regenerated
var health_regeneration: float = 0.0  # Current regen per second after modifiers
var max_health: float = base_max_health
var health: float = max_health

@export_category("Immunity Frames")
@export var immunity_frames_enabled: bool = true # Whether immunity frames are enabled
@export var base_immunity_duration: float = 1.0 # Base duration of immunity after taking damage (in seconds)
var immunity_duration: float = base_immunity_duration
var immunity_timer: float = 0.0  # Tracks immunity frames

@export_category("Passive Regeneration")
## Whether the object should regenerate passively
@export var passive_regen: bool = true
## How long after taking damage does regen begin (in seconds)
@export var max_time_before_health_regen: float = 5.0
## Base time between regen ticks (in seconds)
@export var base_health_regen_interval: float = 0.25
var health_regen_interval: float = base_health_regen_interval
var regen_tick_timer: float = 0.0  # Tracks healing intervals
var hurt_time: float = 0.0

enum ATTRIBUTE_TARGET {
	MAX_HEALTH,
	REGENERATION,
	IMMUNITY_FRAME
}

func _ready():
	max_health = base_max_health
	health = max_health
	immunity_duration = base_immunity_duration
	health_regen_interval = base_health_regen_interval
	health_regeneration = base_health_regeneration

func _process(delta: float) -> void:
	handle_immunity_frames(delta)
	handle_regeneration(delta)
	handle_passive_regen(delta)

func handle_immunity_frames(delta: float):
	if immunity_timer > 0.0:
		immunity_timer = max(immunity_timer - delta, 0.0)
		if immunity_timer == 0.0:
			immunity_ended.emit()

## Handles the continuous regeneration from modifiers (potions, fields, etc.)
func handle_regeneration(delta: float):
	if health_regeneration > 0.0:
		# Calculate the amount to heal this frame based on delta time
		var heal_amount = health_regeneration * delta
		increase_health(heal_amount)

## Only happens when the object is less than a certain threshold of health
func handle_passive_regen(delta: float):
	# Countdown hurt delay timer FIRST
	if hurt_time > 0.0:
		hurt_time = max(hurt_time - delta, 0.0)
		return  # Don't regen if still in hurt delay period
	
	if passive_regen:
		var max_regen_cap = max_health * hurt_percentage
		if (health < max_regen_cap):
			regen_tick_timer += delta
			if regen_tick_timer >= health_regen_interval:
				increase_health(1.0)
				regen_tick_timer = 0.0
		else:
			regen_tick_timer = 0.0  # Reset if fully healed

func _input(_event: InputEvent) -> void:
	if debug:
		if Input.is_action_just_pressed("damage"):
			decrease_health(20, true)

func increase_health(amount: float) -> void:
	if invincible: return
	health += amount
	health = min(health, max_health)
	health_increased.emit(int(amount))

# Force: If we should ignore the immunity frames on the player
func decrease_health(amount: float, force: bool = false) -> void:
	if invincible: return
	# Check if we're in immunity frames
	if !force and (immunity_frames_enabled and immunity_timer > 0.0):
		return  # Ignore damage during immunity frames
	
	# Set hurt time to prevent immediate regen
	hurt_time = max_time_before_health_regen
	health -= amount
	health_decreased.emit(int(amount))
	
	# Start immunity frames if enabled and we're not dead
	if immunity_frames_enabled and health > 0:
		immunity_timer = immunity_duration  # Use the calculated immunity duration
		immunity_started.emit()
	
	if health <= 0:
		health = 0
		discard.emit()

#region Attribute Functions

## Recalculate all attributes and update component values
func recalculate_attributes():
	
	# Recalculate max health
	var new_max_health = AttributeModifier.calculate_attribute_value(attributes, ATTRIBUTE_TARGET.MAX_HEALTH, base_max_health)
	max_health = new_max_health
	
	# Recalculate regeneration rate (direct value, not interval-based)
	health_regeneration = AttributeModifier.calculate_attribute_value(attributes, ATTRIBUTE_TARGET.REGENERATION, base_health_regeneration)
	
	# Recalculate immunity duration
	var new_immunity_duration = AttributeModifier.calculate_attribute_value(attributes, ATTRIBUTE_TARGET.IMMUNITY_FRAME, base_immunity_duration)
	immunity_duration = new_immunity_duration
	
	attributes_updated.emit()
	
	if debug:
		print("Attributes recalculated:")
		print("  Max Health: ", max_health, " (base: ", base_max_health, ")")
		print("  Health Regeneration: ", health_regeneration, " (base: ", base_health_regeneration, ")")
		print("  Immunity Duration: ", immunity_duration, " (base: ", base_immunity_duration, ")")

## Get debug info about current attributes
func get_debug_info() -> String:
	var info = "=== Health Component Status ===\n"
	info += "Base Max Health: " + str(base_max_health) + "\n"
	info += "Current Max Health: " + str(max_health) + "\n"
	info += "Current Health: " + str(health) + "\n"
	info += "Base Health Regeneration: " + str(base_health_regeneration) + "\n"
	info += "Current Health Regeneration: " + str(health_regeneration) + "\n"
	info += "Base Immunity Duration: " + str(base_immunity_duration) + "\n"
	info += "Current Immunity Duration: " + str(immunity_duration) + "\n"
	info += "Base Regen Interval: " + str(base_health_regen_interval) + "\n"
	info += "Current Regen Interval: " + str(health_regen_interval) + "\n\n"
	
	# Create enum name mapping for readable debug output
	var enum_names = {
		ATTRIBUTE_TARGET.MAX_HEALTH: "MAX_HEALTH",
		ATTRIBUTE_TARGET.REGENERATION: "REGENERATION", 
		ATTRIBUTE_TARGET.IMMUNITY_FRAME: "IMMUNITY_FRAME"
	}
	
	info += AttributeModifier.get_attributes_debug_info(self, enum_names)
	return info

#endregion

#region Immunity Frame Functions
## Returns true if currently in immunity frames
func is_immune() -> bool:
	return immunity_frames_enabled and immunity_timer > 0.0

## Returns the remaining immunity time
func get_immunity_time_remaining() -> float:
	return immunity_timer if immunity_frames_enabled else 0.0

## Manually trigger immunity frames (useful for other mechanics)
func start_immunity(duration: float = -1.0) -> void:
	if not immunity_frames_enabled: return
	var immune_duration = duration if duration > 0 else immunity_duration
	immunity_timer = immune_duration
	immunity_started.emit()

## Force end immunity frames early
func end_immunity() -> void:
	if immunity_timer > 0.0:
		immunity_timer = 0.0
		immunity_ended.emit()
#endregion

#region Helper Functions
func is_full_health() -> bool:
	return health == max_health

## Returns the current health as a percentage (0.0 to 1.0)
func get_health_percentage() -> float:
	return health / max_health if max_health > 0 else 0.0

func get_max_health() -> float:
	return max_health

func get_base_max_health() -> float:
	return base_max_health

## Get the current regeneration rate per second
func get_health_regeneration() -> float:
	return health_regeneration

func is_very_hurt():
	return get_health_percentage() <= hurt_percentage
#endregion
