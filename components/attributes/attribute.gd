class_name Attribute
extends Node

## Emitted when the current value changes
signal value_changed(previous_value: float, current_value: float, change_amount: float)

## Emitted when the max value changes
signal max_value_changed(previous_max_value: float, current_max_value: float, change_amount: float)

## Emitted when this container is emptied
signal empty

## Emitted when this container is full
signal full

## Used for scripting / condition checks, so should not include spaces and be all lowercase.
@export var attribute_type: AttributeHelper.TYPE

## Value this attribute starts with per default.
@export var value_start : float = 100

## The maximum value of this container (before attributes), this value should not change
@export var base_max_value: float = 100
# The current max value of this object, this value is changed by attributes
var max_value: float:
	set(amount):
		var prev: float = max_value
		max_value = max(1, amount)
		var change_amount: float = max_value - prev
		max_value_changed.emit(prev, max_value, change_amount)

## The base regeneration of this container (before attributes), this value should not change
@export var base_rate_of_change: float = 0
# The current regeneration rate of this object, this value is changed by attributes
var rate_of_change: float

# The current value of this object, this value is changed by attributes
var value: float:
	set(amount):
		var previous_value: float = value
		value = clamp(amount, 0, max_value)
		if value == 0:
			empty.emit()
		if value == max_value:
			full.emit()
		if value != previous_value:
			var change_amount: float = value - previous_value
			value_changed.emit(previous_value, value, change_amount)

@export var modifiers: Dictionary[String, AttributeModifier]

func _ready() -> void:
	max_value = base_max_value
	rate_of_change = base_rate_of_change
	
	recalculate_attributes()
	
	value = value_start
	
	# Adding this attribute to its host's list
	if AttributeHelper.has_attributes(get_parent()):
		var attributes := AttributeHelper.get_attributes(get_parent())
		attributes.set(attribute_type, self)

func _process(delta: float) -> void:
	## Handles the continuous regeneration from modifiers (potions, fields, etc.)
	if rate_of_change != 0.0:
		# Calculate the amount to heal this frame based on delta time
		var regeneration_amount = rate_of_change * delta
		value += regeneration_amount

#region Attribute Methods
func add_modifier(key: String, modifier: AttributeModifier) -> bool:
	if modifiers.has(key):
		print_debug("Modifier with same name already exist")
		return false
	modifiers.set(key, modifier)
	recalculate_attributes()
	return true

func remove_modifier(key: String) -> bool:
	if modifiers.has(key):
		modifiers.erase(key)
		recalculate_attributes()
		return true
	return false

## Recalculate all attributes and update component values
func recalculate_attributes():
	# Start with base values
	var new_max_value = base_max_value
	var new_rate_of_change = base_rate_of_change
	
	# Apply all modifiers for max_value first (for proper order of operations)
	for modifier_value in modifiers.values():
		var modifier: AttributeModifier = modifier_value
		if modifier.target_variable == "max_value":
			match modifier.operation:
				AttributeModifier.OPERATION_TYPE.ADD_VALUE:
					new_max_value += modifier.value
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_BASE:
					new_max_value += base_max_value * (modifier.value / 100.0)
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_TOTAL:
					new_max_value += new_max_value * (modifier.value / 100.0)
	
	# Apply all modifiers for rate_of_change
	for modifier_value in modifiers.values():
		var modifier: AttributeModifier = modifier_value
		if modifier.target_variable == "rate_of_change":
			match modifier.operation:
				AttributeModifier.OPERATION_TYPE.ADD_VALUE:
					new_rate_of_change += modifier.value
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_BASE:
					new_rate_of_change += base_rate_of_change * (modifier.value / 100.0)
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_TOTAL:
					new_rate_of_change += new_rate_of_change * (modifier.value / 100.0)
	
	# Update the actual values
	max_value = new_max_value
	rate_of_change = new_rate_of_change
	
	# Clamp current value if max_value decreased
	if value > max_value:
		value = max_value

func has_modifier(key: String) -> bool:
	return modifiers.get(key) != null

func get_modifier(key: String) -> AttributeModifier:
	return modifiers.get(key)

#endregion

#region Setter Methods
func increase(amount: float) -> bool:
	if is_full():
		return false
	value += amount
	return true

func decrease(amount: float) -> bool:
	if is_empty():
		return false
	value -= amount
	return true

func set_empty():
	value = 0

func set_full():
	value = max_value
#endregion

#region Getter Methods
func is_full() -> bool:
	return value >= max_value

func is_empty():
	return value <= 0

## Returns a percentage based on fullness
func get_percentage() -> float:
	return value / max_value

## Uses the rate_of_change to determine how long will it take for this container to be full
func get_time_to_full() -> float:
	# Already full
	if is_full():
		return 0.0
	
	# No regeneration or negative regeneration - will never be full
	if rate_of_change <= 0:
		return -1.0
	
	# Calculate remaining value needed and divide by rate
	var remaining_value = max_value - value
	return remaining_value / rate_of_change
#endregion
