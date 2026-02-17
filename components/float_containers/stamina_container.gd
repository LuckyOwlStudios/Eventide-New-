class_name StaminaContainer
extends BaseFloatContainer

enum ENERGY_ATTRIBUTE_TARGET {
	MAX_STAMINA,
	REGENERATION_RATE,
	CONSUMPTION_RATE
}

## Whether this object has unlimited energy and cannot be drained
@export var unlimited: bool = false

@export_group("Passive Regeneration")
## Whether stamina should regenerate passively when not consuming
@export var passive_regen: bool = true
## How long after consuming stamina does regen begin (in seconds), before attributes
@export var _base_time_before_regen: float = 2.0
var _time_before_regen: float = _base_time_before_regen
# A countdown that begins after the last consumption
var _last_consumption_time: float = 0.0
# The rate in which we are consuming stamina
var _consumption_rate: float = 0
# Whether or not we are consuming stamina
var _is_consuming: bool

func _ready() -> void:
	super._ready()
	_base_rate_of_change = 40
	_rate_of_change = _base_rate_of_change
	value_changed.connect(update_last_consume_time)

## Set hurt time to prevent immediate regen
func update_last_consume_time(_previous_value: float, _current_value: float, change_amount: float, _silent: bool):
	if change_amount < 0:
		_last_consumption_time = _time_before_regen

#func _process(delta: float) -> void:
	#
	#if unlimited:
		#return
	#
	## Determine if we are consuming stamina!
	#_is_consuming = _consumption_rate < 0 and _value > 0
	#
	## Consume stamina if we are consuming
	#if is_consuming():
		#if _consumption_rate < 0 and _value > 0:
			## FIXED: Use change_value directly instead of consume_stamina to avoid feedback loop
			#var consumption_amount = _consumption_rate * delta
			#change_value(consumption_amount, false)
	#else:
		## Countdown consumption delay timer
		#if _last_consumption_time > 0.0:
			#_last_consumption_time = max(_last_consumption_time - delta, 0.0)
			#return  # Don't regen if recently consumed stamina
		#
		## Try and regenerate stamina
		#if _last_consumption_time == 0:
			## Handle regeneration
			#super._process(delta)

#func consume_stamina(amount: float) -> bool:
	#if can_consume(amount) and change_value(-amount, false):  # FIXED: Make amount negative
		#_last_consumption_time = _time_before_regen
		#return true
	#else:
		#return false

#func can_consume(amount: float) -> bool:
	#return (_value - amount) > 0
#
### Check whether or not stamina is being consumed
#func is_consuming() -> bool:
	#return _is_consuming
#
#func recalculate_attributes():
	#super.recalculate_attributes()
	## Make sure regeneration rate never gets below 0
	#_rate_of_change = max(_rate_of_change, 0)
	#_consumption_rate = minf(AttributeMod.calculate_attribute_value(attributes, 2, 0), 0)
