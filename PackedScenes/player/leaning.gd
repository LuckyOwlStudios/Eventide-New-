class_name LeaningComponent
extends SpringArm3D

## How much you can lean
@export var lean_amount: float

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("tilt_left"):
		pass
	if Input.is_action_just_pressed("tilt_right"):
		pass
