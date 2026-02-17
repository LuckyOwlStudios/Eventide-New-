## A Camera used to spectate locations around the map.
class_name SurveillanceCamera extends RoomFixture

## How far can this camera see
@export var radius: float = 64
## How far down can this camera see?
@export var min_pitch_deg: float = -60
## How far up can this camera see?
@export var max_pitch_deg: float = 60
## How fast this camera rotates
@export var rotation_speed_deg: float = 100

# Conversion of deg to rad, because its what's actually used in the code
@onready var min_pitch: float = deg_to_rad(min_pitch_deg)
@onready var max_pitch: float = deg_to_rad(max_pitch_deg)
@onready var rotation_speed: float = deg_to_rad(rotation_speed_deg)

@onready var light_mesh: MeshInstance3D = $Yaw/Pitch/surveillance_camera/cam/light
var material: StandardMaterial3D

enum STATE {
	OFF,
	IDLE,
	POSSESSED,
	IN_USE
}

var initial_yaw: float
var initial_pitch: float
var location_name: String
var light: bool
var light_on_state: bool = false
var light_time: float
var state: STATE = STATE.POSSESSED

# Possessed Controls
var sweep_angle: float = deg_to_rad(90)  # How far to sweep left/right (45° each direction)
var sweep_time: float = 0.0
var sweep_duration: float = 8.0  # Time to complete one full sweep (left to right)

# For X rotation
@onready var yaw: Node3D = $Yaw
# For Y rotation
@onready var pitch: Node3D = $Yaw/Pitch
@onready var detection_field: DetectionField3D = $DetectionField

func turned_on():
	state = STATE.IDLE

func turned_off():
	state = STATE.OFF

func _ready() -> void:
	if structure:
		structure.cameras.append(self)
		if debug:
			print("Added New Camera: ", self, ". New Camera List: ", structure.cameras)
	
	# Needed for the possessed rotations when searching for a player
	initial_yaw = yaw.rotation.y
	initial_pitch = pitch.rotation.x
	
	# Make material unique so changes only affect this camera
	material = light_mesh.get_active_material(0).duplicate()
	light_mesh.set_surface_override_material(0, material)

func _process(delta: float) -> void:
	handle_light(delta)
	handle_possessed(delta)

func handle_light(delta: float) -> void:
	match state:
		STATE.IN_USE, STATE.POSSESSED:
			light_time += delta
			if light_time >= 0.5:
				light_time = 0.0
				blink()
		STATE.IDLE:
			light_on()
		STATE.OFF:
			light_off()

func blink() -> void:
	light_on_state = !light_on_state
	if light_on_state:
		light_on()
	else:
		light_off()

func light_on():
	material.emission_energy_multiplier = 100
	material.emission = Color.RED

func light_off():
	material.emission_energy_multiplier = 0
	material.emission = Color.BLACK

func handle_possessed(delta: float):
	if detection_field.character:
		sweep_time = 0.0  # Reset sweep when tracking
		rotate_and_elevate(delta, detection_field.character.yaw.global_position)
	else:
		# Idle sweep behavior
		sweep_time += delta
		
		# Calculate sweep progress (0 to 1 and back)
		var sweep_progress = fmod(sweep_time, sweep_duration * 2.0) / sweep_duration
		if sweep_progress > 1.0:
			sweep_progress = 2.0 - sweep_progress  # Reverse direction
		
		# Calculate target yaw angle (oscillate between -sweep_angle and +sweep_angle)
		var target_yaw = initial_yaw + (sweep_progress - 0.5) * 2.0 * sweep_angle
		
		# Smoothly rotate to target
		yaw.rotation.y = lerp_angle(yaw.rotation.y, target_yaw, delta * 2.0)
		
		# Reset pitch to initial when not tracking
		pitch.rotation.x = lerp_angle(pitch.rotation.x, initial_pitch, delta * 2.0)

#region Automatic Aiming
func rotate_and_elevate(delta: float, current_target:Vector3) -> void:
	# Project the target onto the XZ plane of the turret
	# but first adjust by the global position because
	# the global basis is purely orientation, not position.
	var rotation_targ: Vector3 = get_projected(current_target - yaw.global_position, yaw.global_basis.y)
	# But! You also need to account for changes in position,
	# so add back in the global position adjustment.
	rotation_targ = rotation_targ + yaw.global_position

	# Get the angle from the body's facing direction (z)
	# to the projected point. Since the point is projected
	# onto the plane, this should be the angle the body
	# should rotate to face along only one axis.
	var y_angle:float = get_angle_to_target(yaw.global_position, rotation_targ, yaw.global_basis.z)
	
	# Rotate toward target
	# Calculate sign to rotate left or right.
	var rotation_sign:float = sign(yaw.to_local(current_target).x)
	# Calculate step size and direction. Use min to avoid
	# over-rotating. Just snap to the desired angle if it's
	# less than what we would rotate this frame.
	var final_y:float = rotation_sign * min(rotation_speed * delta, y_angle)
	yaw.rotate_y(final_y)
	
	# Rotation is complete, now we elevate.
	# Project the target onto the ZY plane of the head
	# but first adjust by the global position because
	# the global basis is purely orientation, not position.
	var elevation_targ:Vector3 = get_projected(current_target - pitch.global_position, pitch.global_basis.x)
	# But! You also need to account for changes in position,
	# so add back in the global position adjustment.
	elevation_targ = elevation_targ + pitch.global_position
	
	# Get the angle from the head's facing direction (z)
	# to the projected point. Since the point is projected
	# onto the plane, this should be the angle the head
	# should rotate to face along only one axis.
	var x_angle:float = get_angle_to_target(pitch.global_position, elevation_targ, pitch.global_basis.z)
	
	# Elevate toward target.
	# Calculate sign to elevate up or down.
	# There's an extra negative sign because pitching up is negative.
	var elevation_sign:float = -sign(pitch.to_local(current_target).y)
	# Calculate step size and direction. Use min to avoid
	# over-rotating. Just snap to the desired angle if it's
	# less than what we would rotate this frame.
	var final_x: float = elevation_sign * min(rotation_speed * delta, x_angle)
	pitch.rotate_x(final_x)
	# Clamp elevation within limits.
	# Reverse and negate max and min because up is negative and
	# down is positive.
	pitch.rotation.x = clamp(
		pitch.rotation.x,
		min_pitch,   # -60° in radians (looking down)
		max_pitch    # +60° in radians (looking up)
	)
func get_angle_to_target(seeker_pos:Vector3, target_pos:Vector3, facing_dir:Vector3) -> float:
	# Pre: target_pos is a Vector3 representing x,y,z
	# coordinates in space.
	# seeker_pos is a Vector3 representing x,y,z
	# coordinates in space.
	# facing_dir is a Vector3 representing the direction
	# we want to find the angle with respect to.
	# Post: Uses Law of Cosines to calculate and
	# return the difference between heading angle
	# (facing_dir) and global angle to target
	# (dir_to) in radians.
	# Typically, facing_dir will be -seeker.global_transform.basis.z
	# but it can be useful to ask about 
	# seeker.global_transform.basis.y to see if target
	# is above or below, or use seeker.global_transform.basis.x
	# to see if target is to the left or right.
	# Return value guaranteed to be between 0 and pi
	var dir_to = seeker_pos.direction_to(target_pos)
	# Normalizing IS necessary under certain circumstances.
	facing_dir = facing_dir.normalized()
	dir_to = dir_to.normalized()
	return acos(facing_dir.dot(dir_to))
func get_projected(pos:Vector3, normal:Vector3) -> Vector3:
	# Project position "pos" onto the plane with the given normal vector.
	# https://math.stackexchange.com/questions/728481/3d-projection-onto-a-plane
	# "projected" is the vector indicating how far above/below
	# the target is from the plane of rotation.
	normal = normal.normalized()
	var projection:Vector3 = (pos.dot(normal) / normal.dot(normal)) * normal
	# By subtracting projection from position, we get the
	# projected point.
	return pos - projection
#endregion
