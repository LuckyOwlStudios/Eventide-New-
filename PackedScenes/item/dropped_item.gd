class_name DroppedItem
extends RigidBody3D

@export var item_stack: ItemStack
@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var mesh_instance: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	add_to_group("Item")
	setup()

func setup():
	if not item_stack:
		item_stack = ItemStack.PLACEHOLDER
	mesh_instance.mesh = BoxMesh.new()

func pick_up(player: Player):
	var possible_inv: Node = CodeUtil.get_child_of_type(player, Inventory)
	if possible_inv is Inventory:
		if possible_inv.add_item(item_stack):
			queue_free()
