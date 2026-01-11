@abstract
class_name AdvancedCharacterBody3D 
extends CharacterBody3D

@export var debug: bool = false

var in_ship: bool # Determines if this character should be deleted during a jump

# Orientation Variables
var up_move_direction: Vector3
var forward_move_direction: Vector3
var right_move_direction: Vector3

@onready var yaw: Node3D = $Yaw
@onready var pitch: Node3D = $Yaw/Pitch

@abstract
func can_move() -> bool
