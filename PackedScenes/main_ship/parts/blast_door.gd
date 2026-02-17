@tool
class_name BlastDoor
extends Door

@onready var interactable_object: InteractableObject = $InteractableObject
@onready var left_mover_node: MoverNode3D = $LeftMoverNode3D
@onready var right_mover_node: MoverNode3D = $RightMoverNode3D

func _ready() -> void:
	interactable_object.interacted.connect(func(player: Player): open = !open)

func can_open() -> bool:
	return not left_mover_node.is_moving and not right_mover_node.is_moving

func change_state(is_open: bool):
	left_mover_node.move_to_end = is_open
	right_mover_node.move_to_end = is_open
