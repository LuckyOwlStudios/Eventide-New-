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
	_reset()
	process_mode = Node.PROCESS_MODE_PAUSABLE
	
	set_collision_mask_value(1, false)
	set_collision_mask_value(3, true)

func _input(_event: InputEvent) -> void:
	if is_colliding():
		if Input.is_action_just_pressed("interact"):
			var object: Node3D = get_collider()
			if object is InteractableObject:
				object.interact(player)
			elif object is DroppedItem:
				object.pick_up(player)

func _process(_delta: float) -> void:
	if is_colliding():
		var object: Node3D = get_collider()
		if object is InteractableObject:
			icon.show()
			icon.texture = INTERACT
			text.text = object.prompt(player)
		if object is DroppedItem:
			icon.show()
			icon.texture = INTERACT
			text.text = object.item_stack.item.name
		state = STATE.INTERACT
	elif state != STATE.NONE:
		_reset()

func _reset():
		icon.hide()
		text.text = ""
		state = STATE.NONE
