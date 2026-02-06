## This class is responsible for handling player interaction with the environment! Scans for [InteractableObject]
class_name InteractionHandler extends RayCast3D

@export var player: Player

const CROSS = preload("uid://cgrh8ke5csavq")
const INTERACT = preload("uid://eua1cyifhgbg")
const SHOOT = preload("uid://cc6gnxas4fgyk")

@onready var icon: TextureRect = $"FullScreen/Center/TextureRect"
@onready var text: RichTextLabel = $"FullScreen/Center/RichTextLabel"

enum STATE {
	NONE,
	INTERACT
}
var state: STATE = STATE.NONE

func _ready() -> void:
	reset()
	process_mode = Node.PROCESS_MODE_PAUSABLE
	
	set_collision_mask_value(1, false)
	set_collision_mask_value(3, true)

func _input(_event: InputEvent) -> void:
	if is_colliding():
		if Input.is_action_just_pressed("interact"):
			var object: Node3D = get_collider()
			if object.is_in_group("Interactable"):
				var interactable_object: InteractableObject = object
				interactable_object.interact(player)

func _process(_delta: float) -> void:
	if is_colliding():
		var object: Node3D = get_collider()
		if object is InteractableObject:
			var interactable_object: InteractableObject = object as InteractableObject
			icon.show()
			icon.texture = INTERACT
			text.text = interactable_object.prompt(player)
		state = STATE.INTERACT
	elif state != STATE.NONE:
		reset()

func reset():
		icon.hide()
		text.text = ""
		state = STATE.NONE
