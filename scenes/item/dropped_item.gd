class_name DroppedItem
extends RigidBody3D

@export var item_stack: ItemStack
@onready var interactable_object: InteractableObject = $InteractableObject

func _ready() -> void:
	add_to_group("Item")
	interactable_object.set_prompt_callback(_prompt)
	interactable_object.interacted.connect(_interact)
	setup()

func setup():
	if not item_stack:
		item_stack = ItemStack.EMPTY

func _prompt(_player: Player) -> String:
	if item_stack.item:
		return item_stack.item.name
	else:
		return "Placeholder"

func _interact(player: Player):
	if player.inventory_component:
		var inventory: Inventory = player.inventory_component
		if inventory.add_item(item_stack):
			queue_free()
