## This component is able to display a percentage bar of any [BaseFloatContainer] passed into it
class_name ProgressBarReader
extends ProgressBar

## The component we are reading from
@export var container_component: BaseFloatContainer

func _ready() -> void:
	if container_component:
		container_component.value_changed.connect(_value_updated)
		container_component.max_value_changed.connect(_max_value_updated)
		# Initialize the progress bar with current values
		call_deferred("late_setup")

func late_setup():
	value = container_component._value
	max_value = container_component._max_value

@warning_ignore("unused_parameter")
func _value_updated(previous_value: float, current_value: float, change_amount: float, silent: bool):
	value = current_value

@warning_ignore("unused_parameter")
func _max_value_updated(current_max_value: float, previous_max_value: float, change_amount: float, silent: bool):
	max_value = current_max_value
