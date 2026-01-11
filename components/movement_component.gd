## Component that handles movement input and controls.
## Movement direction is local to the character's orientation.
class_name MovementComponent extends Node

@export var character: AdvancedCharacterBody3D

var health_component: HealthComponent
var stamina_component: StaminaComponent

enum Movement_Type {
	GROUND,
	FLYING
}
var movement_type : Movement_Type
var input_dir: Vector3
var boost: bool

func _ready() -> void:
	# Only run when the game isn't paused
	process_mode = PROCESS_MODE_PAUSABLE
	
	# If this object has a HealthComponent, we will set it here to use it
	var possible_health_component = get_parent().get_node_or_null("HealthComponent")
	if possible_health_component and possible_health_component is HealthComponent:
		health_component = possible_health_component
	
	# If this object has a StaminaComponent, we will set it here to use it
	var possible_stamina_component = get_parent().get_node_or_null("StaminaComponent")
	if possible_stamina_component and possible_stamina_component is StaminaComponent:
		health_component = possible_stamina_component

func _process(_delta: float) -> void:
	handle_movement_input()
	if movement_type == Movement_Type.GROUND:
		handle_jump_input()

func _physics_process(delta: float) -> void:
	if character.can_move():
		move_character(delta)

func move_character(delta: float):
	# Target velocity based on input
	# Normalize input direction (avoiding faster diagonal movement)
	var target_velocity = Vector3.ZERO
	if input_dir.length_squared() > 0.0001:
		target_velocity = input_dir.normalized() * character.speed
	var gravity = character.get_gravity()
	# Lerp to smoothly transition to the target velocity
	if character.is_on_floor():
		character.velocity = character.velocity.lerp(character.velocity.project(character.up) + target_velocity, delta * 10.0)  # 10.0 controls lerp speed
	elif gravity.length(): # This allows the player to still control their movement in the air slightly if gravity is present.
		character.velocity = character.velocity.lerp(character.velocity.project(character.up) + target_velocity, delta)  # 10.0 controls lerp speed

#region Movement Input Handling
func handle_movement_input() -> void:
	# Reset input values every frame
	input_dir = Vector3.ZERO
	
	# Update movement directions from character orientation
	update_movement_directions()
	
	# Process directional input
	process_input()
	
	# Determine movement type and speed
	determine_movement_type()

func update_movement_directions() -> void:
	# Get relative forward and right directions from Yaw node
	character.forward_move_direction = -character.yaw.global_transform.basis.z
	character.right_move_direction = character.yaw.global_transform.basis.x
	character.up_move_direction = character.global_transform.basis.y

func process_input() -> void:
	# Set movement direction based on input
	if Input.is_action_pressed("move_backward"):
		input_dir -= character.forward_move_direction
	if Input.is_action_pressed("move_forward"):
		input_dir += character.forward_move_direction
	if Input.is_action_pressed("move_left"):
		input_dir -= character.right_move_direction
	if Input.is_action_pressed("move_right"):
		input_dir += character.right_move_direction
	if movement_type == Movement_Type.FLYING:
		if Input.is_action_pressed("move_up"):
			input_dir += character.up_move_direction
		if Input.is_action_just_pressed("move_down"):
			input_dir -= character.up_move_direction
	boost = Input.is_action_pressed("boost")

func determine_movement_type() -> void:
	var was_sprinting = character.movement_type == character.MOVEMENT_TYPE.SPRINTING
	
	# If there is a health component, we will use it to determine if the player should slow down when hurt.
	var is_very_hurt = health_component.is_very_hurt() if health_component else false
	
	# Handle crouching (always available)
	if Input.is_action_pressed("crouch"):
		set_crouch_movement(was_sprinting)
		return
	
	# Handle floor-based movement
	if character.is_on_floor():
		handle_floor_movement(was_sprinting, is_very_hurt)
	else:
		handle_air_movement(was_sprinting)
#endregion

#region Movement Type Setters
func set_crouch_movement(was_sprinting: bool) -> void:
	character.movement_type = character.MOVEMENT_TYPE.CROUCHING
	
	if was_sprinting:
		stamina_component.stop_consuming_stamina()
	
	if Input.is_action_pressed("sneak"):
		character.speed = character.crawl_speed
	else:
		character.speed = character.crouch_speed

func handle_floor_movement(was_sprinting: bool, is_very_hurt: bool) -> void:
	# Check for sprint (disabled if very hurt)
	if can_sprint(is_very_hurt) and Input.is_action_pressed("boost") and input_dir != Vector3.ZERO:
		set_sprint_movement(was_sprinting)
	elif Input.is_action_pressed("sneak"):
		set_sneak_movement(was_sprinting)
	else:
		set_walk_movement(was_sprinting)

func handle_air_movement(was_sprinting: bool) -> void:
	# Stop sprinting when airborne
	if was_sprinting:
		stamina_component.stop_consuming_stamina()
	
	# Set air movement (could create AIR movement type if needed)
	character.movement_type = character.MOVEMENT_TYPE.STANDING
	character.speed = character.walk_speed

func set_sprint_movement(was_sprinting: bool) -> void:
	character.movement_type = character.MOVEMENT_TYPE.SPRINTING
	character.speed = character.sprint_speed
	
	if not was_sprinting:
		stamina_component.start_consuming_stamina(15.0)

func set_sneak_movement(was_sprinting: bool) -> void:
	character.movement_type = character.MOVEMENT_TYPE.SNEAKING
	character.speed = character.sneak_speed
	
	if was_sprinting:
		stamina_component.stop_consuming_stamina()

func set_walk_movement(was_sprinting: bool) -> void:
	character.movement_type = character.MOVEMENT_TYPE.STANDING
	
	# Reduce walking speed by half if very hurt, that's if the HealthComponent exist
	var is_very_hurt = health_component.is_very_hurt() if health_component else false
	if is_very_hurt:
		character.speed = character.walk_speed * 0.5
	else:
		character.speed = character.walk_speed
	
	if was_sprinting:
		stamina_component.stop_consuming_stamina()
#endregion

#region Jump Handling
func handle_jump_input() -> void:
	if Input.is_action_just_pressed("move_up"):
		attempt_jump()

func attempt_jump() -> void:
	# Check if jump is allowed
	if not can_jump():
		return
	
	# Perform jump
	character.velocity += character.up * character.jump_power - character.velocity.project(character.up)
	play_jump_sound()

func play_jump_sound() -> void:
	pass
	#character.step_audio_streamer.stream = character.PLAYER_JUMP
	#character.step_audio_streamer.play()
#endregion

#region Movement Validation
func can_sprint(is_very_hurt: bool) -> bool:
	return not is_very_hurt and stamina_component and not stamina_component.is_exhausted

func can_jump() -> bool:
	# Must be on floor to jump
	if not character.is_on_floor():
		return false
	
	# Cannot jump if very hurt
	var is_very_hurt = health_component.is_very_hurt() if health_component else false
	if is_very_hurt:
		return false
	
	return true
#endregion
