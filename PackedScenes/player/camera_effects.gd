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

var original_camera_position: Vector3 = Vector3.ZERO

# Optional integration with other components
var health: HealthAttribute

@onready var camera_animation_player: AnimationPlayer = $CameraAnimationPlayer

func _ready() -> void:
	var possible_health = AttributeHelper.has_attributes(player)
	if possible_health:
		health = AttributeHelper.get_attributes(player).get(AttributeHelper.TYPE.HEALTH)
	
	EventHandler.ship_jump_begins.connect(_jump_effect)

func _jump_effect():
	camera_animation_player.play("warp")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if enableBobbing:
		_headbob(delta)
	_fov_warpping(delta)
	_process_camera_tilt(delta)

func _headbob(delta):
	# Head bob
	t_bob += delta * player.velocity.length() * float(player.is_on_floor())
	var bobbing_offset = _setHeadbobPosition(t_bob)
	# Apply the bobbing offset to the camera position
	transform.origin = bobbing_offset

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
	if health:
		is_very_hurt = health.is_injured()
	var target_injury_tilt = injury_tilt_degrees if is_very_hurt else 0.0
	current_injury_tilt = lerp(current_injury_tilt, target_injury_tilt, delta * injury_tilt_speed)
	
	# Get movement direction and vertical velocity
	var move_dir = player.movement_dir.normalized()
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

# Add a function to temporarily disable tilt (useful for cutscenes, etc.)
func set_tilt_enabled(enabled: bool) -> void:
	enableTilt = enabled

# Add a function to get current tilt values (useful for UI or debugging)
func get_current_tilt() -> Vector3:
	return Vector3(current_pitch_tilt, current_roll_tilt, current_injury_tilt)
