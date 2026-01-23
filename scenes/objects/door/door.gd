class_name Door 
extends Node3D

## The point in-which we will rotate, model of the door should be a child of this node
@export var rotation_point: Node3D
## How fast the door swings
@export var swing_speed: float = 3.0
## How much the door swings (in degrees)
@export var max_swing: float = 90.0

var opened: bool = false
var target_rotation: float = 0.0

@onready var interactable_object: InteractableObject = $metal_door/group/InteractableObject
@onready var collision: CollisionShape3D = $metal_door/group/CollisionShape3D

func _ready() -> void:
	interactable_object.interacted.connect(toggle_door)

func _physics_process(delta: float) -> void:
	# Smoothly rotate to target rotation
	var current_y = rotation_point.rotation_degrees.y
	var new_rotation = lerp_angle(
		deg_to_rad(current_y), 
		deg_to_rad(target_rotation), 
		swing_speed * delta
	)
	rotation_point.rotation_degrees.y = rad_to_deg(new_rotation)
	
	# Disable collision when door is swinging (not at target rotation)
	var current_rotation = rotation_point.rotation_degrees.y
	var is_at_target = abs(current_rotation - target_rotation) < 1
	collision.disabled = !is_at_target

func toggle_door(_player: Player):
	opened = !opened
	target_rotation = max_swing if opened else 0.0
