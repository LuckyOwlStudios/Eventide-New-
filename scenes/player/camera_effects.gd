class_name CameraEffects extends Camera3D

@export var player: Player

# FOV Changes Variables
const BASE_FOV: float = 75.0
const FOV_CHANGE: float = 1.25
var mouse_delta: Vector2 = Vector2.ZERO

@export_group("Camera bobbing variables")
@export var enableBobbing: bool = true
@export var camera_bobbing_frequency: float = 3.2
@export var camera_bobbing_amplitude: float = 0.05
var t_bob: float = 0.0
var pos: Vector3 = Vector3.ZERO
var previous_camera_pos : Vector3 = Vector3.ZERO  # Track previous x position

@export_group("Camera tilt variables")
@export var enableTilt : bool = true
@export var tiltRotationValue : float = 2.0  # Maximum tilt in degrees
@export var tiltRotationSpeed : float = 4.0   # How fast the tilt responds

# Additional tilt variables for vertical movement
@export var pitchTiltValue : float = 10.0     # Maximum pitch tilt in degrees
@export var fallTiltMultiplier : float = 2.0  # Extra tilt when falling fast

# Injury tilt variables
@export var injury_tilt_degrees : float = 5.0  # How much to tilt when very hurt
@export var injury_tilt_speed : float = 2.0     # How fast injury tilt responds

# Internal tilt tracking
var current_roll_tilt: float = 0.0
var current_pitch_tilt: float = 0.0
var current_injury_tilt: float = 0.0

@export_group("Screen Shake Variables")
@export var enable_screen_shake: bool = true
@export var max_shake_intensity: float = 0.5  # Maximum shake distance
@export var shake_decay_rate: float = .1     # How fast shake fades out

# Screen shake tracking
var shake_intensity: float = 0.0
var shake_timer: float = 0.0
var shake_offset: Vector3 = Vector3.ZERO
var original_camera_position: Vector3 = Vector3.ZERO

# Optional integration with other components
var health_component: HealthComponent
var movement_component: MovementComponent

func _ready() -> void:
	var possible_health_component = player.get_node("HealthComponent")
	if possible_health_component:
		health_component = possible_health_component as HealthComponent
	
	var possible_movement_component = player.get_node("MovementComponent")
	if possible_movement_component:
		movement_component = possible_movement_component as MovementComponent

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if enableBobbing:
		_headbob(delta)
	_fov_warpping(delta)
	_process_camera_tilt(delta)
	_process_screen_shake(delta)

func _headbob(delta):
	# Head bob
	t_bob += delta * player.velocity.length() * float(player.is_on_floor())
	original_camera_position = _setHeadbobPosition(t_bob)

func _process_screen_shake(delta: float):
	if not enable_screen_shake:
		shake_offset = Vector3.ZERO
		transform.origin = original_camera_position
		return
	
	if shake_intensity > 0:
		# Update shake timer for random movement
		shake_timer += delta * 50.0  # Speed of shake oscillation
		
		# Generate random shake offset
		shake_offset.x = sin(shake_timer) * randf_range(-1.0, 1.0) * shake_intensity
		shake_offset.y = cos(shake_timer * 1.1) * randf_range(-1.0, 1.0) * shake_intensity
		shake_offset.z = sin(shake_timer * 0.9) * randf_range(-1.0, 1.0) * shake_intensity * 0.5
		
		# Decay shake intensity over time
		shake_intensity = lerp(shake_intensity, 0.0, delta * shake_decay_rate)
		
		# Stop shaking when intensity is very low
		if shake_intensity < 0.01:
			shake_intensity = 0.0
			shake_offset = Vector3.ZERO
	else:
		shake_offset = Vector3.ZERO
	
	# Apply final position (headbob + shake)
	transform.origin = original_camera_position + shake_offset

func _fov_warpping(delta):
	var velocity_clamped = clamp(player.velocity.length(), 0.5, 2)
	var target_fov = BASE_FOV + FOV_CHANGE * velocity_clamped
	fov = lerp(fov, target_fov, delta * 8.0)

func _setHeadbobPosition(time: float) -> Vector3:
	pos = Vector3.ZERO
	pos.y = sin(time * camera_bobbing_frequency) * camera_bobbing_amplitude
	pos.x = cos(time * camera_bobbing_frequency / 2) * camera_bobbing_amplitude
	return pos

func _process_camera_tilt(delta: float) -> void:
	if not enableTilt or player == null:
		# If tilt is disabled, smoothly return to neutral
		current_roll_tilt = lerp(current_roll_tilt, 0.0, delta * tiltRotationSpeed)
		current_pitch_tilt = lerp(current_pitch_tilt, 0.0, delta * tiltRotationSpeed)
		current_injury_tilt = lerp(current_injury_tilt, 0.0, delta * injury_tilt_speed)
		_apply_tilt()
		return
	
	# === INJURY TILT ===
	var is_very_hurt = false
	if health_component:
		is_very_hurt = health_component.is_very_hurt()
	
	var target_injury_tilt = injury_tilt_degrees if is_very_hurt else 0.0
	current_injury_tilt = lerp(current_injury_tilt, target_injury_tilt, delta * injury_tilt_speed)
	
	# Get movement direction and vertical velocity
	var move_dir = movement_component.input_dir.normalized()
	var is_on_floor = player.is_on_floor()
	var fall_velocity = player.velocity.y
	
	# Get the head's rotation to align tilt with view direction
	var head_node = get_parent().get_parent()  # Camera3D -> Pitch -> Head
	var head_basis = head_node.global_transform.basis
	
	# === HORIZONTAL TILT (Roll) ===
	var target_roll_tilt = 0.0
	if move_dir.length() > 0.1:
		# Calculate strafe based on input direction relative to head
		var strafe_amount = move_dir.dot(head_basis.x)  # Right direction
		target_roll_tilt = -strafe_amount * tiltRotationValue
		target_roll_tilt = clamp(target_roll_tilt, -tiltRotationValue, tiltRotationValue)
	
	# === VERTICAL TILT (Pitch) ===
	var target_pitch_tilt = 0.0
	
	if not is_on_floor:
		# Tilt based on vertical velocity when airborne
		target_pitch_tilt = clamp(fall_velocity * 2.0, -pitchTiltValue * fallTiltMultiplier, pitchTiltValue)
	else:
		# On ground - use input direction for pitch tilt
		if move_dir.length() > 0.1:
			var forward_input = move_dir.dot(-head_basis.z)  # Forward is -z
			target_pitch_tilt = clamp(forward_input * pitchTiltValue * 0.3, -pitchTiltValue * 0.3, pitchTiltValue * 0.3)
	
	# === SMOOTH INTERPOLATION ===
	current_roll_tilt = lerp(current_roll_tilt, target_roll_tilt, delta * tiltRotationSpeed)
	current_pitch_tilt = lerp(current_pitch_tilt, target_pitch_tilt, delta * tiltRotationSpeed * 0.7)
	
	# Apply the tilts
	_apply_tilt()

func _apply_tilt() -> void:
	# Convert degrees to radians and apply rotation
	var roll_rad = deg_to_rad(current_roll_tilt + current_injury_tilt)
	var pitch_rad = -deg_to_rad(current_pitch_tilt)
	
	# Create rotation from Euler angles (pitch, yaw, roll)
	# We only want to affect pitch and roll, keeping yaw at 0
	var tilt_rotation = Vector3(pitch_rad, 0.0, roll_rad)
	
	# Apply the tilt rotation to the camera
	# This preserves any existing rotation while adding our tilt
	rotation = tilt_rotation

# === SCREEN SHAKE FUNCTIONS ===

# Main function to trigger screen shake
func add_screen_shake(intensity: float, duration: float = -1.0):
	if not enable_screen_shake:
		return
	
	# Add to current shake intensity (allows stacking multiple shakes)
	shake_intensity = min(shake_intensity + intensity, max_shake_intensity)
	
	# If duration is specified, override the decay
	if duration > 0:
		var tween = create_tween()
		tween.tween_method(_set_shake_intensity, shake_intensity, 0.0, duration)

func _set_shake_intensity(value: float):
	shake_intensity = value

# Convenient preset shake functions
func small_shake():
	add_screen_shake(0.1, 0.3)

func medium_shake():
	add_screen_shake(0.25, 0.5)

func large_shake():
	add_screen_shake(0.4, 0.8)

func explosion_shake():
	add_screen_shake(max_shake_intensity, 1.0)

# Stop shake immediately
func stop_shake():
	shake_intensity = 0.0
	shake_offset = Vector3.ZERO

# Add a function to temporarily disable tilt (useful for cutscenes, etc.)
func set_tilt_enabled(enabled: bool) -> void:
	enableTilt = enabled

# Add a function to get current tilt values (useful for UI or debugging)
func get_current_tilt() -> Vector3:
	return Vector3(current_pitch_tilt, current_roll_tilt, current_injury_tilt)
