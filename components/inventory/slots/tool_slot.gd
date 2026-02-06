class_name ToolSlot
extends Slot

func can_add(_item: Item) -> bool:
	return _item.item_type == Item.ITEM_TYPE.TOOL
