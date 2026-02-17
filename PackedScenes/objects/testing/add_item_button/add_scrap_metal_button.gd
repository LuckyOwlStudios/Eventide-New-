extends Node3D

const SCRAP_METAL = preload("uid://bocf0gai1n8mo")
const DROPPED_ITEM = preload("uid://dtoqtuad1ca3s")

@onready var interactable_object: InteractableObject = $InteractableObject

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interactable_object.interacted.connect(_interacted)
	interactable_object.set_prompt_callback(_prompt)

func _prompt(_player: Player) -> String:
	return "ADD SCRAP METAL"

func _interacted(_player: Player):
	var new_dropped_item: DroppedItem = DROPPED_ITEM.instantiate()
	
	var scrap_metal_item_stack: ItemStack = ItemStack.new()
	scrap_metal_item_stack.item = SCRAP_METAL
	new_dropped_item.item_stack = scrap_metal_item_stack
	
	new_dropped_item.global_position = global_position + Vector3.BACK
	WorldHandler.world.add_child(new_dropped_item)
