@abstract
class_name AdvancedCharacterBody3D
extends CharacterBody3D

signal room_changed()

@export var attributes: Dictionary[AttributeHelper.TYPE, Attribute]

## Optional: A container for an [InventoryComponent]
@export var inventory_container: Inventory

var _is_sitting: bool = false:
	set(value):
		_is_sitting = value
		collision_shape.disabled = _is_sitting
		set_physics_process(!_is_sitting)
var seat: Sittable

# This is to get the current room the character is in.
var current_room: Room
var in_ship: bool # Determines if this character should be deleted during a jump

# Orientation Variables
var up_move_direction: Vector3
var forward_move_direction: Vector3
var right_move_direction: Vector3
var up: Vector3

@onready var yaw: Node3D = $Yaw
@onready var pitch: Node3D = $Yaw/Pitch
@onready var collision_shape: CollisionShape3D = $CollisionShape3D

func _ready() -> void:
	_setup_collisions()

func _setup_collisions():
	CollisionHandler.set_collision_layers_to_be_in(self, 
		CollisionHandler.CHARACTERS)
	CollisionHandler.set_collision_layers_to_scan_for(self, 
		CollisionHandler.WORLD, 
		CollisionHandler.CHARACTERS)

func die():
	EventHandler.character_dies.emit(self)

func _process(_delta: float) -> void:
	update_orientation_variables()

## Update movement directions from character orientation
func update_orientation_variables():
	# Get relative forward and right directions from Yaw node
	forward_move_direction = -yaw.global_transform.basis.z
	right_move_direction = yaw.global_transform.basis.x
	up_move_direction = global_transform.basis.y

@abstract
func can_move() -> bool

@abstract
func can_boost() -> bool

@abstract 
func can_jump() -> bool

func has_health() -> bool:
	return attributes.has(AttributeHelper.TYPE.HEALTH)

func get_health() -> HealthAttribute:
	return attributes.get(AttributeHelper.TYPE.HEALTH)

func has_stamina() -> bool:
	return attributes.has(AttributeHelper.TYPE.STAMINA)

func get_stamina() -> StaminaAttribute:
	return attributes.get(AttributeHelper.TYPE.STAMINA)

func set_sitting(value):
	_is_sitting = value

func is_sitting() -> bool:
	return _is_sitting

func _input(event: InputEvent) -> void:
	if is_sitting() and Input.is_action_pressed("crouch"):
		seat.get_off(self)
