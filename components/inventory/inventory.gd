class_name Inventory
extends Node

## The inventory: [br]slot_index -> Item
@export var inventory: Array[Slot]

## Tries to add the [ItemStack] to the inventory slot
## Tries to add the [ItemStack] to the inventory, prioritizing stacking
func add_item(itemstack: ItemStack) -> bool:
	var remaining_count = itemstack.count
	
	# First pass: try to stack with existing items
	for i in range(inventory.size()):
		if remaining_count <= 0:
			break
			
		var slot = inventory[i]
		if not slot.is_empty():
			var existing_stack = slot.get_item_stack()
			if existing_stack.item == itemstack.item:
				var space_available = itemstack.item.max_stack_size - existing_stack.count
				var amount_to_add = mini(remaining_count, space_available)
				
				if amount_to_add > 0:
					existing_stack.count += amount_to_add
					remaining_count -= amount_to_add
	
	# Second pass: use empty slots for remaining items
	while remaining_count > 0:
		var free_slot_index = find_empty_slot_index()
		if free_slot_index == -1:
			# No more space, update the original itemstack with remaining count
			itemstack.count = remaining_count
			return false
		
		var slot = inventory[free_slot_index]
		var new_stack = ItemStack.new()
		new_stack.item = itemstack.item
		new_stack.count = mini(remaining_count, itemstack.item.max_stack_size)
		
		if slot.set_item(new_stack):
			remaining_count -= new_stack.count
		else:
			itemstack.count = remaining_count
			return false
	
	itemstack.count = 0  # Successfully added everything
	return true

func add_item_to_slot(itemstack: ItemStack, slot_index: int) -> bool:
	# This is empty - needs implementation
	if is_index_out_of_bounds(slot_index):
		return false
	
	return inventory[slot_index].set_item(itemstack)

## New method to work on
## Finds a slot index that contains the same item type and can accept more of that item
func find_slot_index_with_similar_item(target_item: Item) -> int:
	for i in range(inventory.size()):
		var slot = inventory[i]
		if not slot.is_empty():
			var slot_item_stack = slot.get_item_stack()
			# Check if it's the same item and has space for more
			if (slot_item_stack.item == target_item and 
				slot_item_stack.count < target_item.max_stack_size):
				return i
	return -1

## Finds a slot index that is empty
func find_empty_slot_index() -> int:
	for i in range(inventory.size()):
		if inventory[i].is_empty():
			return i
	return -1

## Returns the [ItemStack] in the requested.
## [br] - If the index is out of bounds, we will return [constant ItemStack.EMPTY]
func get_item(slot_index: int) -> ItemStack:
	if is_index_out_of_bounds(slot_index):
		return ItemStack.PLACEHOLDER
	var slot: Slot = inventory.get(slot_index)
	return slot.get_item_stack()

func is_index_out_of_bounds(slot_index: int) -> bool:
	return slot_index < 0 or slot_index >= inventory.size()

func clear_inventory():
	get_item(1)
	for slot in inventory:
		if slot:
			slot.clear()
