## This is for any character in the game that walks
class_name WalkingCharacterBody3D
extends AdvancedCharacterBody3D

enum MOVEMENT_TYPE {
	STANDING, # When the character is just standing
	WALKING, # When the character is walking
	SPRINTING, # When the character is sprinting
	CROUCHING, # When the character is crouched down
	STROLLING, # When the character is walking slowly
	SNEAKING # When the character is crouched down and walking slowly
}

# Movement Variables
@export var walk_speed: float = 4.0
@export var jump_power: float = 6.0
@export var sprint_speed_modifier: float = 1.5
@export var crouch_speed_modifier: float = 0.5
var movement_dir: Vector3
var speed: float  # This will be calculated dynamically
var movement_type: MOVEMENT_TYPE = MOVEMENT_TYPE.STANDING;
var was_in_air : bool = false;
var max_fall_speed: float = 0.0
var fall_damage_threhold: float = 10.0; # This will determine how the character is moving in this handler
var previous_step_trigger: float = 0.0  # Generic step trigger for all entities

# Collision Variables
## Width of the character's Hitbox
@export var width: float = .4
## Height of the character's Hitbox
@export var height: float = 1.9
var head_height: float

# Stair variables
@onready var step_ahead_ray_cast: RayCast3D = $StepAheadRayCast
@onready var step_below_ray_cast: RayCast3D = $StepBelowRayCast
@export var max_step_height: float = 0.5
var snapped_to_stairs_last_frame: bool = false
var last_frame_was_on_floor = -INF

@onready var step_audio_player: RaytracedAudioPlayer3D = $StepAudioPlayer

# A Dictionary used to store predicates that determine if this character can run.
# Other nodes will use the 
var _can_move_predicates: Dictionary[int, String]
var _can_run_predicates: Dictionary[int, String]
var _can_jump_predicates: Dictionary[int, String]

func _enter_tree() -> void:
	add_to_group("Characters")
	
func _ready() -> void:
	super._ready()
	# General Initiation
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Head Initiation
	head_height = height * 0.8
	yaw.position.y = head_height
	
	# Collision Initiation
	collision_shape.get_shape().set("radius", width / 2)
	collision_shape.get_shape().set("height", height)
	step_ahead_ray_cast.target_position.y = -(max_step_height  + 0.05)
	step_below_ray_cast.target_position.y = -(max_step_height  + 0.25)
	
	if _health_container:
		get_health().entered_injured_state.connect(_add_injured_predicate)
		get_health().exited_injured_state.connect(_remove_injured_predicate)

func _add_injured_predicate():
	add_can_run_predicate(get_health().get_instance_id(), "Too injured")
	add_can_jump_predicate(get_health().get_instance_id(), "Too injured")

func _remove_injured_predicate():
	remove_can_run_predicate(get_health().get_instance_id())
	remove_can_jump_predicate(get_health().get_instance_id())

func jump():
	if can_jump():
		velocity += up * jump_power - velocity.project(up)

var was_very_hurt: bool = false

func _physics_process(delta: float) -> void:
	# Update speed based on current movement type and modifiers
	handle_gravity(delta)
	if is_crouching() or is_sneaking():
		yaw.position.y = lerp(yaw.position.y, head_height / 2, delta * 10.0)
		collision_shape.get_shape().set("height", height / 2)
		collision_shape.position.y = 0.5
	else:
		yaw.position.y = lerp(yaw.position.y, head_height, delta * 10.0)
		collision_shape.get_shape().set("height", height)
		collision_shape.position.y = 1.0
	
	if not _snap_up_stairs_check(delta):
		move_and_slide()
		_snap_down_to_stairs_check()

# Rest of your existing methods remain the same...
func handle_gravity(delta: float) -> void:
	var gravity = get_gravity()
	if gravity.length() > 0:
		up = -gravity.normalized()
	else:
		up = global_transform.basis.y

	up_direction = up

	if !is_on_floor():
		velocity += gravity * delta
		var fall_speed = velocity.dot(-up)
		if fall_speed > max_fall_speed:
			max_fall_speed = fall_speed

	if was_in_air and is_on_floor():
		on_landed(max_fall_speed)
		max_fall_speed = 0.0  # Reset
	was_in_air = !is_on_floor()

# Virtual method that each entity type can override
func get_step_trigger(delta: float) -> float:
	return sin(delta * 3.0 * velocity.length())

func on_landed(fall_velocity: float) -> void:
	if fall_velocity < 1.5: 
		return
	if fall_velocity > fall_damage_threhold:
		if has_health():
			get_health().decrease_health(fall_velocity, false)

func is_surface_too_steep(normal: Vector3) -> bool:
	return normal.angle_to(up_direction) > self.floor_max_angle

func run_body_test_motion(from: Transform3D, motion: Vector3, result = null) -> bool:
	if not result: result = PhysicsTestMotionResult3D.new()
	var params = PhysicsTestMotionResult3D.new()
	params.from = from
	params.motion = motion
	return PhysicsServer3D.body_test_motion(self.get_rid(), params, result)

func _snap_down_to_stairs_check() -> void:
	var did_snap := false
	# Modified slightly from tutorial. I don't notice any visual difference but I think this is correct.
	# Since it is called after move_and_slide, _last_frame_was_on_floor should still be current frame number.
	# After move_and_slide off top of stairs, on floor should then be false. Update raycast incase it's not already.
	step_below_ray_cast.force_raycast_update()
	var floor_below : bool = step_below_ray_cast.is_colliding() and not is_surface_too_steep(step_below_ray_cast.get_collision_normal())
	var was_on_floor_last_frame = Engine.get_physics_frames() == last_frame_was_on_floor
	if not is_on_floor() and velocity.y <= 0 and (was_on_floor_last_frame or snapped_to_stairs_last_frame) and floor_below:
		var body_test_result = KinematicCollision3D.new()
		if self.test_move(self.global_transform, Vector3(0, -max_step_height, 0), body_test_result):
			if self is Player:
				var player := self as Player
				player.save_camera_pos_for_smoothing()
			var translate_y = body_test_result.get_travel().y
			self.position.y += translate_y
			apply_floor_snap()
			did_snap = true
	snapped_to_stairs_last_frame = did_snap

func _snap_up_stairs_check(delta) -> bool:
	if not is_on_floor() and not snapped_to_stairs_last_frame: return false
	# Don't snap stairs if trying to jump, also no need to check for stairs ahead if not moving
	if self.velocity.y > 0 or (self.velocity * Vector3(1,0,1)).length() == 0: return false
	var expected_move_motion = self.velocity * Vector3(1,0,1) * delta
	var step_pos_with_clearance = self.global_transform.translated(expected_move_motion + Vector3(0, max_step_height * 2, 0))
	# Run a body_test_motion slightly above the pos we expect to move to, towards the floor.
	#  We give some clearance above to ensure there's ample room for the player.
	#  If it hits a step <= MAX_STEP_HEIGHT, we can teleport the player on top of the step
	#  along with their intended motion forward.
	var down_check_result = KinematicCollision3D.new()
	if (self.test_move(step_pos_with_clearance, Vector3(0,-max_step_height*2,0), down_check_result)
	and (down_check_result.get_collider().is_class("StaticBody3D") or down_check_result.get_collider().is_class("CSGShape3D"))):
		var step_height = ((step_pos_with_clearance.origin + down_check_result.get_travel()) - self.global_position).y
		# Note I put the step_height <= 0.01 in just because I noticed it prevented some physics glitchiness
		# 0.02 was found with trial and error. Too much and sometimes get stuck on a stair. Too little and can jitter if running into a ceiling.
		# The normal character controller (both jolt & default) seems to be able to handled steps up of 0.1 anyway
		if step_height > max_step_height or step_height <= 0.01 or (down_check_result.get_position() - self.global_position).y > max_step_height: return false
		step_ahead_ray_cast.global_position = down_check_result.get_position() + Vector3(0, max_step_height, 0) + expected_move_motion.normalized() * 0.1
		step_ahead_ray_cast.force_raycast_update()
		if step_ahead_ray_cast.is_colliding() and not is_surface_too_steep(step_ahead_ray_cast.get_collision_normal()):
			if self is Player:
				var player := self as Player
				player.save_camera_pos_for_smoothing()
			self.global_position = step_pos_with_clearance.origin + down_check_result.get_travel()
			apply_floor_snap()
			snapped_to_stairs_last_frame = true
			return true
	return false

## Whether or not this character can move
func can_move() -> bool:
	return _can_move_predicates.is_empty() and not is_sitting()

## Add a reason this character can't move
func add_can_move_predicate(unique_id: int, reason: String):
	_can_move_predicates.set(unique_id, reason)

## Remove the reason this character couldn't move
func remove_can_move_predicate(unique_id: int):
	_can_move_predicates.erase(unique_id)

## Whether or not this character can sprint
func can_boost() -> bool:
	# If any predicate returns true (blocking condition), can't boost
	return _can_run_predicates.is_empty() and on_floor() and not is_sitting() and has_stamina() and get_stamina().can_consume(1)

## Add a reason this character can't run
func add_can_run_predicate(unique_id: int, reason: String):
	_can_run_predicates.set(unique_id, reason)

## Remove the reason this character couldn't run
func remove_can_run_predicate(unique_id: int):
	_can_run_predicates.erase(unique_id)

## Whether or not this character can jump
func can_jump() -> bool:
	return _can_jump_predicates.is_empty() and on_floor()

## Add a reason this character can't jump
func add_can_jump_predicate(unique_id: int, reason: String):
	_can_jump_predicates.set(unique_id, reason)

## Remove the reason this character couldn't jump
func remove_can_jump_predicate(unique_id: int):
	_can_jump_predicates.erase(unique_id)

## If this character is on the floor
func on_floor() -> bool:
	return is_on_floor()  or snapped_to_stairs_last_frame

## If this character is standing still
func is_standing() -> bool:
	return movement_type == MOVEMENT_TYPE.STANDING

## If this character is standing walking
func is_walking() -> bool:
	return movement_type == MOVEMENT_TYPE.WALKING

## If this character is standing sprinting
func is_sprinting() -> bool:
	return movement_type == MOVEMENT_TYPE.SPRINTING

## If this character is standing crouching
func is_crouching() -> bool:
	return movement_type == MOVEMENT_TYPE.CROUCHING

## If this character is walking slow
func is_strolling() -> bool:
	return movement_type == MOVEMENT_TYPE.STROLLING

## If this character is crouched and walking slow
func is_sneaking() -> bool:
	return movement_type == MOVEMENT_TYPE.SNEAKING

func set_standing() -> void:
	movement_type = MOVEMENT_TYPE.STANDING
	speed = walk_speed

func set_walking() -> void:
	movement_type = MOVEMENT_TYPE.WALKING
	speed = walk_speed

func set_sprinting() -> void:
	movement_type = MOVEMENT_TYPE.SPRINTING
	speed = walk_speed * sprint_speed_modifier

func set_crouching():
	movement_type = MOVEMENT_TYPE.CROUCHING
	speed = walk_speed * crouch_speed_modifier

func set_strolling():
	movement_type = MOVEMENT_TYPE.STROLLING
	speed = walk_speed * 0.5

## Sneaking is when a character is crouched down and walking slowly
func set_sneaking() -> void:
	movement_type = MOVEMENT_TYPE.SNEAKING
	speed = walk_speed * 0.25
