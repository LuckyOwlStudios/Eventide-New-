## A CameraRig is a node we can attach to a character to get the character's perspective
class_name PlayerCameraRig
extends Node3D

@export var player: Player
var original_y: float

@onready var leaning_component: LeaningComponent = $Yaw/Pitch/LeaningComponent
@onready var spring_arm: SpringArm3D = $Yaw/Pitch/LeaningComponent/SpringArm3D

func _ready() -> void:
	original_y = position.y

func _physics_process(delta: float) -> void:
	if player.sitting_component.is_sitting:
		leaning_component.position = Vector3(0, -0.5, 0)
		spring_arm.spring_length = 0.5
	else:
		leaning_component.position = Vector3(0, -1, 0)
		spring_arm.spring_length = 1
	
	if player.is_crouching() or player.is_sneaking():
		position.y = lerp(position.y, original_y - 1, delta * 10.0)
	else:
		position.y = lerp(position.y, original_y, delta * 10.0)
