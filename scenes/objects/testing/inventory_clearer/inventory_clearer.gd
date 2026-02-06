extends Node3D

@onready var interactable_object: InteractableObject = $InteractableObject

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interactable_object.interacted.connect(_interacted)
	interactable_object.set_prompt_callback(_prompt)

func _prompt(_player: Player) -> String:
	return "CLEAR INVENTORY"

func _interacted(player: Player):
	if player.inventory_component:
		player.inventory_component.clear_inventory()
