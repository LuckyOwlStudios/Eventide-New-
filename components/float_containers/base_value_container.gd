## This is a base container that holds a value, a max value.
class_name BaseFloatContainer
extends Node

enum ATTRIBUTE_TARGET {
	MAX_VALUE,
	REGENERATION_RATE
}

## Emitted when the current value changes
signal value_changed(previous_value: float, current_value: float, change_amount: float, silent: bool)

## Emitted when the max value changes
signal max_value_changed(previous_max_value: float, current_max_value: float, change_amount: float)

## Emitted when this container is emptied
signal empty

## Emitted when this container is full
signal full

@export var attribute_name: String

## The value of this container
@export var _value: float

## The maximum value of this container (before attributes), this value should not change
@export var _base_max_value: float = 100
var _max_value: float # The current max value of this object, this value is changed by attributes

## The base regeneration of this container (before attributes), this value should not change
@export var _base_rate_of_change: float = 0
var _rate_of_change: float # The current regeneration rate of this object, this value is changed by attributes

## All of the attributes this container has
@export var attributes: Dictionary[String, AttributeModifier] = {}

func _ready() -> void:
	_max_value = _base_max_value
	_value = _max_value
	_rate_of_change = _base_rate_of_change

func _process(delta: float) -> void:
	## Handles the continuous regeneration from modifiers (potions, fields, etc.)
	if _rate_of_change != 0.0:
		# Calculate the amount to heal this frame based on delta time
		var regeneration_amount = _rate_of_change * delta
		change_value(regeneration_amount, false)

## Used to change the value of this container
func change_value(amount: float, silent: bool) -> bool:
	var old_value: float = _value
	_value += amount
	_value = clampf(_value, 0, _max_value)
	var change_amount: float = _value - old_value
	if change_amount != 0.0:
		value_changed.emit(old_value, _value, change_amount, silent)
		if _value == 0:
			empty.emit()
		elif _value == _max_value:
			full.emit()
		return true
	else:
		return false

func set_value(value: float):
	var old_value: float = _value
	_value = value
	_value = clampf(_value, 0, _max_value)
	var change_amount: float = _value - old_value
	value_changed.emit(old_value, _value, change_amount, false)

## Used to change the max value of this container
func change_max_value(new_value: float) -> bool:
	var old_max_value: float = _max_value
	_max_value = new_value
	var change_amount: float = _max_value - old_max_value
	if change_amount != 0:
		max_value_changed.emit(old_max_value, _max_value, change_amount)
		return true
	else:
		return false

## Recalculate all attributes and update component values
func recalculate_attributes():
	
	# Recalculate max value
	_max_value = AttributeMod.calculate_attribute_value(attributes, 0, _base_max_value)
	
	# Recalculate regeneration rate (direct value, not interval-based)
	_rate_of_change = AttributeMod.calculate_attribute_value(attributes, 1, _base_rate_of_change)

## Empties the container
func set_empty():
	var old_value: float = _value
	_value = 0
	var change_amount: float = _value - old_value
	if old_value != 0:
		value_changed.emit(old_value, _value, change_amount, false)
	empty.emit()

## Fills the container
func set_full():
	var old_value: float = _value
	_value = _max_value
	var change_amount: float = _value - old_value
	if old_value != _max_value:
		value_changed.emit(old_value, _value, change_amount, false)
	full.emit()

## Returns the value of the container
func get_value() -> float:
	return _value

## Returns the value of the container
func get_max_value() -> float:
	return _max_value

## Returns a percentage based on fullness
func get_percentage() -> float:
	return _value / _max_value

## How long will it take for this container to be full base on its _rate_of_change variable
func get_time_to_full() -> float:
	# Already full
	if is_full():
		return 0.0
	
	# No regeneration or negative regeneration - will never be full
	if _rate_of_change <= 0:
		return -1.0
	
	# Calculate remaining value needed and divide by rate
	var remaining_value = _max_value - _value
	return remaining_value / _rate_of_change

## Returns whether this container is full
func is_full() -> bool:
	return _value >= _max_value

## Returns whether this container is full
func is_empty() -> bool:
	return _value == 0
