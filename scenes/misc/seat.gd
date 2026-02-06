class_name Seat
extends RemoteTransform3D

@onready var interactable_object: InteractableObject = $InteractableObject
@onready var point: Node3D = $Point

func _ready() -> void:
	interactable_object.interacted.connect(_interacted)

func _interacted(player: Player):
	if not player.is_sitting():
		player.set_sitting(true)
		player.seat = self
		remote_path = player.get_path()

func get_off(player: AdvancedCharacterBody3D):
	player.set_sitting(false)
	player.seat = null
	remote_path = get_path()
	player.global_position = point.global_position
