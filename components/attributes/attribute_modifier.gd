class_name AttributeModifier
extends Resource

enum OPERATION_TYPE {
	ADD_VALUE, ## Adds the value
	ADD_MULTIPLIED_BASE, ## Multiplies with the base value
	ADD_MULTIPLIED_TOTAL ## Multiplies at the end with the total
}

## The variable we are targeting
@export var target_variable: String
## The amount we changing the target_variable by
@export var value: float
## How the value is applied to the target_variable
@export var operation: OPERATION_TYPE
## [Optional] How long this attribute will last (0 = infinite)
@export var duration: float = 0

func _init(_target_variable: String = "", _value: float = 0, _operation: OPERATION_TYPE = OPERATION_TYPE.ADD_VALUE) -> void:
	if target_variable.is_empty():
		target_variable = _target_variable
	if value == 0:
		value = _value
	operation = _operation

## Calculate the final modifier value based on operation type
func calculate_modifier_value(base_value: float, current_total: float) -> float:
	match operation:
		OPERATION_TYPE.ADD_VALUE:
			return value
		OPERATION_TYPE.ADD_MULTIPLIED_BASE:
			return base_value * (value / 100.0)
		OPERATION_TYPE.ADD_MULTIPLIED_TOTAL:
			return current_total * (value / 100.0)
		_:
			return 0.0
