class_name WalkingCharacterBody3D
extends AdvancedCharacterBody3D

@export var walk_speed: float = 5.0;
@export var jump_power: float = 5.2
var sprint_speed: float = 7.0
var sneak_speed: float = 2.0
var crouch_speed: float = 3.0
var crawl_speed: float = 1.0
var speed: float  # This will be calculated dynamically

# Collision Variables
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@export var width: float = 1 # Width of the character's Hitbox
@export var height: float = 2 # Height of the character's Hitbox
var head_height: float
var crouching_offset: float = 0.6 # offset 

# Stair variables
@onready var step_ahead_ray_cast: RayCast3D = $StepAheadRayCast
@onready var step_below_ray_cast: RayCast3D = $StepBelowRayCast
@export var max_step_height: float = 0.5
var snapped_to_stairs_last_frame: bool = false
var last_frame_was_on_floor = -INF

# Movement Variables
enum MOVEMENT_TYPE {
	STANDING,
	WALKING,
	SPRINTING,
	STROLLING,
	CROUCHING,
	SNEAKING,
}

var movement_type: MOVEMENT_TYPE = MOVEMENT_TYPE.STANDING;
var was_in_air : bool = false;
var max_fall_speed: float = 0.0
var fall_damage_threhold: float = 10.0; # This will determine how the character is moving in this handler
var up: Vector3
var down: Vector3
var previous_step_trigger: float = 0.0  # Generic step trigger for all entities
var sitting: bool

@onready var step_audio_player: RaytracedAudioPlayer3D = $StepAudioPlayer

func _enter_tree() -> void:
	add_to_group("Characters")
	
func _ready() -> void:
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

@warning_ignore("unused_parameter")
func _process(delta: float) -> void:
	pass
	#if step_sound_detector_ray_cast.is_colliding() and step_sound_detector_ray_cast.get_collider() is AdvancedStaticBody3D:
		#var object: AdvancedStaticBody3D = step_sound_detector_ray_cast.get_collider()
		#step_sound = MaterialHandler.sound_library.get(object.surface_sound, MaterialHandler.STEP_DIRT)
	#else:
		#step_sound = MaterialHandler.STEP_DIRT

func _physics_process(delta: float) -> void:
	# Update speed based on current movement type and modifiers
	if sitting:
		return
	handle_gravity(delta)
	if is_on_floor(): 
		last_frame_was_on_floor = Engine.get_physics_frames()
		_play_step_sound(delta)
	if movement_type == MOVEMENT_TYPE.CROUCHING:
		yaw.position.y = lerp(yaw.position.y, head_height - crouching_offset, delta * 10.0)
	else:
		yaw.position.y = lerp(yaw.position.y, head_height, delta * 10.0)
	
	if not _snap_up_stairs_check(delta):
		move_and_slide()
		_snap_down_to_stairs_check()

# Rest of your existing methods remain the same...
func handle_gravity(delta: float) -> void:
	var gravity = get_gravity()
	if gravity.length() > 0:
		down = gravity.normalized()
		up = -down
	else:
		down = -transform.basis.y
		up = -down

	self.up_direction = up

	if !is_on_floor():
		velocity += gravity * delta
		var fall_speed = velocity.dot(down)
		if fall_speed > max_fall_speed:
			max_fall_speed = fall_speed

	if was_in_air and is_on_floor():
		on_landed(max_fall_speed)
		max_fall_speed = 0.0  # Reset
	was_in_air = !is_on_floor()

@warning_ignore("unused_parameter")
func _play_step_sound(delta: float) -> void:
	pass
	## Get step trigger value - for Player this comes from camera bobbing, 
	## for other entities it could be different
	#var step_trigger = get_step_trigger(delta)
	#
	## Play step sound at the peak of the trigger on either side
	#if (previous_step_trigger > 0 and step_trigger <= 0) or (previous_step_trigger < 0 and step_trigger >= 0):
		#step_audio_streamer.stream = step_sound
		#step_audio_streamer.play()
	#previous_step_trigger = step_trigger

# Virtual method that each entity type can override
func get_step_trigger(delta: float) -> float:
	return sin(delta * 3.0 * velocity.length())

func on_landed(fall_velocity: float) -> void:
	if fall_velocity < 1.5: return;
	#step_audio_streamer.stream = step_sound
	#step_audio_streamer.play()
	if fall_velocity > fall_damage_threhold:
		var health_component: HealthComponent = find_child("HealthComponent")
		if (health_component != null):
			health_component.decrease_health(int(fall_velocity), true);
			#player_hud._hurt_effect(int(fall_velocity))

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

# Is multiplayer authority checks if THIS player instance is controlled by THIS client!
func can_move() -> bool:
	return not sitting

func can_jump() -> bool:
	return true

func sits_down() -> void:
	sitting = true
	disable_mode = CollisionObject3D.DISABLE_MODE_MAKE_STATIC

func stand_up() -> void:
	sitting = false
	disable_mode = CollisionObject3D.DISABLE_MODE_REMOVE

func on_floor() -> bool:
	return is_on_floor()  or snapped_to_stairs_last_frame
