class_name ItemStack
extends Resource

const PLACEHOLDER = preload("uid://bwt3tkvwffn7k")

@export var item: Item
@export var count: int = 1

func get_item_name() -> String:
	if item:
		return item.name
	else:
		return "Empty"
