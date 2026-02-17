class_name Slot
extends Resource

## Item this slot is holding
@export var _item_stack: ItemStack = ItemStack.PLACEHOLDER

## Whether or not we can add the said stack to this slot
@warning_ignore("unused_parameter")
func can_add(item_stack: ItemStack) -> bool:
	return true

## Whether or not we can remove the said stack to this slot
@warning_ignore("unused_parameter")
func can_remove(item_stack: ItemStack) -> bool:
	return true

## Returns the [ItemStack] in this Slot
func get_item_stack() -> ItemStack:
	return _item_stack

func set_item(item_stack: ItemStack) -> bool:
	if can_add(item_stack):
		_item_stack = item_stack
		return true
	return false

## Is this slot empty
func is_empty() -> bool:
	return _item_stack == ItemStack.PLACEHOLDER

## Clear this slot
func clear():
	_item_stack = ItemStack.PLACEHOLDER
