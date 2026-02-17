@tool
class_name MainHatch
extends Door

@export var debug: bool

@export var animation_player: AnimationPlayer
@onready var interactable_object: InteractableObject = $InteractableObject

func _ready() -> void:
	EventHandler.ship_jump_begins.connect(func(): open = false)
	EventHandler.ship_jump_ends.connect(func(): open = true)
	interactable_object.interacted.connect(func(player: Player): open = !open)

func can_open() -> bool:
	return debug or not animation_player.is_playing()

func can_close() -> bool:
	return debug or not animation_player.is_playing()

func change_state(is_open: bool):
	if is_open:
		animation_player.play("open")
	else:
		animation_player.play_backwards("open")
