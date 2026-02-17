class_name JumpDrive
extends Node3D

@onready var interactable_object: InteractableObject = $Console/InteractableObject

func _ready() -> void:
	interactable_object.interacted.connect(_on_interact)
	interactable_object.set_can_interact_callback(_can_interact)

func _on_interact(player: Player):
	WorldHandler.world.jump()

func _can_interact(player: Player):
	return false
