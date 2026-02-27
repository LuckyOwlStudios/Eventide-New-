## This node is used for characters to sit on
class_name Sittable
extends RemoteTransform3D

## Where the character will appear after leaving the chair
@export var leave_marker: Marker3D
## Determines the max yaw the player can rotate relative to the chair's direction in either direction
@export var max_look_angle: float = 90
## Determines if the player can stand up after sitting down
@export var force_sit: bool = false

@onready var interactable_object: InteractableObject = $InteractableObject

func _ready() -> void:
	interactable_object.interacted.connect(_interacted)

func _interacted(subject: Node3D):
	sit_down(subject)

func sit_down(subject: Node3D):
	if has_sitting_properties(subject):
		var sitting_component := get_sitting_component(subject)
		if not sitting_component.is_sitting:
			sitting_component.seat = self
			subject.yaw.rotation = rotation
			remote_path = subject.get_path()

func stand_up(subject: Node3D):
	if force_sit:
		return
	
	if has_sitting_properties(subject):
		var sitting_component := get_sitting_component(subject)
		sitting_component.seat = null
		remote_path = get_path()
		subject.global_position = leave_marker.global_position

func has_sitting_properties(subject: Node3D) -> bool:
	return subject.get("sitting_component") is SittableHandler

func get_sitting_component(subject: Node3D) -> SittableHandler:
	return subject.get("sitting_component") as SittableHandler
