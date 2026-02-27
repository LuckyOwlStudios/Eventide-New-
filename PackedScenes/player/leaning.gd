class_name LeaningComponent
extends Node3D

## How much you can lean
@export var lean_amount: float = 15
@export var lean_speed: float = 5.0

var current_lean: float = 0.0
var target_lean: float = 0.0

# Track current lean state
enum LEAN_STATE {
	NEUTRAL,
	LEANING_LEFT,
	LEANING_RIGHT
}

var lean_state: LEAN_STATE = LEAN_STATE.NEUTRAL

func _process(delta: float) -> void:
	handle_lean_input()
	apply_lean(delta)

func handle_lean_input():
	# Toggle lean states on key press
	if Input.is_action_just_pressed("tilt_left"):
		if lean_state == LEAN_STATE.LEANING_LEFT:
			lean_state = LEAN_STATE.NEUTRAL  # Return to neutral if already leaning left
		else:
			lean_state = LEAN_STATE.LEANING_LEFT  # Start leaning left
	
	if Input.is_action_just_pressed("tilt_right"):
		if lean_state == LEAN_STATE.LEANING_RIGHT:
			lean_state = LEAN_STATE.NEUTRAL  # Return to neutral if already leaning right
		else:
			lean_state = LEAN_STATE.LEANING_RIGHT  # Start leaning right
	
	# Set target lean based on current state
	match lean_state:
		LEAN_STATE.NEUTRAL:
			target_lean = 0.0
		LEAN_STATE.LEANING_LEFT:
			target_lean = lean_amount
		LEAN_STATE.LEANING_RIGHT:
			target_lean = -lean_amount

func apply_lean(delta: float):
	current_lean = lerp(current_lean, target_lean, lean_speed * delta)
	rotation_degrees.z = current_lean

# Optional: Add a method to check current lean state
func is_leaning() -> bool:
	return lean_state != LEAN_STATE.NEUTRAL

func get_lean_direction() -> String:
	match lean_state:
		LEAN_STATE.LEANING_LEFT:
			return "left"
		LEAN_STATE.LEANING_RIGHT:
			return "right"
		_:
			return "neutral"
