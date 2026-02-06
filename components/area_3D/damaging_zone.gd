## A [Area3D] attachable node that damages [Node3D]s that have [HealthContainer]
class_name DamagingZone3D
extends Node

@export_range(0.1, 100, 0.1, "or_greater") var damaging_amount: float = 10.0
@export var area: Area3D

func _ready() -> void:
	if not area:
		var possible_area: Area3D = get_parent()
		if possible_area is Area3D:
			area = possible_area as Area3D
	
	if area:
		area.body_entered.connect(_body_entered)
		area.body_exited.connect(_body_exited)

func _body_entered(body: Node3D):
	if body is AdvancedCharacterBody3D:
		if body.has_health():
			AttributeModifier.add_attribute(body.get_health(), HealthContainer.HEALTH_ATTRIBUTE_TARGET.REGENERATION, str(get_instance_id()), -damaging_amount, AttributeModifier.OPERATION_TYPE.ADD_VALUE)

func _body_exited(body: Node3D):
	if body is AdvancedCharacterBody3D:
		if body.has_health():
			AttributeModifier.remove_attribute(body.get_health(), str(get_instance_id()))
