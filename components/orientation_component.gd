## This component is used to orient an object upward based on the gravity direction.
class_name OrientationComponent extends Node

# The object we are orienting
var object: Node3D
@export var alignment_speed: float = 5.0  # How fast the object rotates to align

var down: Vector3
var up: Vector3
var forward: Vector3

func _ready():
	if not object and get_parent() is Node3D:
		object = get_parent()
		forward = -object.global_transform.basis.z
		if object is RigidBody3D:
			object.lock_rotation = true

func _physics_process(delta: float) -> void:
	if not object:
		return
	
	var gravity: Vector3
	
	if object is RigidBody3D or object is CharacterBody3D:
		# Get the gravity direction
		gravity = object.get_gravity()
	else:
		# Use a default gravity direction
		gravity = Vector3(0, -9.8, 0)  # Standard downward gravity
	
	if gravity.length() > 0:
		down = gravity.normalized()
		up = -down  # Up direction is opposite of gravity
	else:
		down = Vector3(0, -1, 0)  # Default down
		up = Vector3(0, 1, 0)    # Default up
	
	_orient_object(object, forward, gravity, alignment_speed, delta)

static func _orient_object(object_to_orient: Node3D, forward_dir: Vector3, gravity: Vector3, alignment_speed: float, delta: float):
	if not object_to_orient:
		return
		
	# Recalculate forward direction while keeping it perpendicular to up
	forward_dir = (forward_dir - -gravity.normalized() * forward_dir.dot(-gravity.normalized())).normalized()
	
	# Create the new basis with correct up and forward directions
	var target_basis := Basis.looking_at(forward_dir, -gravity.normalized())
	
	# Smoothly rotate to the new orientation
	object_to_orient.transform.basis = object_to_orient.transform.basis.slerp(target_basis, alignment_speed * delta).orthonormalized()
