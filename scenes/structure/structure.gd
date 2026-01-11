@tool
class_name Structure extends Node3D

enum STRUCTURE_TYPE {
	MAIN_SHIP,
	HUMAN_SHIP,
	CORRUPT_SHIP,
	SPACE_STATION
}

## The type of structure
@export var type: STRUCTURE_TYPE
## All the rooms that exist on this structure
## - Rooms must be a child of this node and will add themselves on ready
@export var rooms: Array[Room] = []
## All the cameras on this structure
@export var cameras: Array[SurveillanceCamera]
## All the powered parts the structure.
@export var powered_parts: Node3D
# Whether this facility is powered.
var powered: bool

@onready var power_container_component: PowerContainerComponent

func get_power_level() -> float:
	return power_container_component.power_level

func get_power_capacity() -> float:
	return power_container_component.power_capacity

#region Setup
func _notification(what: int) -> void:
	if what == NOTIFICATION_ENTER_TREE or what == NOTIFICATION_CHILD_ORDER_CHANGED:
		update_configuration_warnings()
	if what == NOTIFICATION_ENTER_TREE:
		setup_required_nodes()
func setup_required_nodes():
	if not has_node("PowerContainerComponent"):
		var new_power_container_component: PowerContainerComponent = PowerContainerComponent.new()
		new_power_container_component.name = "PowerContainerComponent"
		add_child(new_power_container_component)
		new_power_container_component.owner = get_tree().edited_scene_root
func _get_configuration_warnings() -> PackedStringArray:
	var warnings: PackedStringArray = []
	
	if not has_node("PowerContainerComponent"):
		warnings.append("Missing 'PowerContainerComponent' child node.")
	
	return warnings
#endregion
