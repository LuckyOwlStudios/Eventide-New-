## Component that handles movement input and controls.
## Movement direction is local to the character's orientation.
class_name PlayerControlledWalkingController extends WalkingController

func _ready() -> void:
	# Only run when the game isn't paused
	process_mode = PROCESS_MODE_PAUSABLE

func _process(_delta: float) -> void:
	
	# Handle jumping
	if Input.is_action_just_pressed("move_up") and character.can_jump():
		character.velocity += character.up * character.jump_power - character.velocity.project(character.up)
	
	# Reset input values every frame
	character.movement_dir = Vector3.ZERO
	
	# Set movement direction based on input
	if Input.is_action_pressed("move_forward"):
		character.movement_dir += character.forward_move_direction
	if Input.is_action_pressed("move_backward"):
		character.movement_dir -= character.forward_move_direction
	if Input.is_action_pressed("move_left"):
		character.movement_dir -= character.right_move_direction
	if Input.is_action_pressed("move_right"):
		character.movement_dir += character.right_move_direction
	
	# Handle unique behavior
	if Input.is_action_pressed("crouch") or Input.is_action_pressed("stroll"):
		if Input.is_action_pressed("crouch") and Input.is_action_pressed("stroll"):
			character.set_sneaking()
		elif Input.is_action_pressed("crouch"):
			character.set_crouching()
		elif Input.is_action_pressed("stroll"):
			character.set_strolling()
		return
	
	# Normal movement
	if character.movement_dir != Vector3.ZERO:
		if Input.is_action_pressed("boost") and character.can_boost():
			character.set_sprinting()
		else:
			character.set_walking()
	else:
		character.set_standing()
