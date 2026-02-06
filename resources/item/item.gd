class_name Item
extends Resource

enum ITEM_TYPE {
	BASIC,
	TOOL,
	WEAPON,
	RESOURCE
}

## The name of the item
@export var name: String
## A breif explanation of what the item is
@export_multiline var description: String
## What type of item is it? Used to determine which slot it goes in and other functionality
@export var item_type: ITEM_TYPE = ITEM_TYPE.BASIC
## How many of this item can fit in a single stack
@export var max_stack_size: int = 64
## Means this item must be held on the active hand and cannot be swapped off.
@export var two_handed: bool
## The model of this item
@export var model: PackedScene
