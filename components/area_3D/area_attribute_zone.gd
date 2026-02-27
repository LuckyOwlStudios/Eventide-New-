## This [Area3D] affects attributes on objects that enter it
class_name AttributeModifierArea3D
extends Area3D

enum TYPE {
	HEALTH,
	STAMINA
}

## All of the modifiers this zone holds, the enum determines which attribute to target
@export var attribute_modifiers: Dictionary[TYPE, AttributeModifier]

var unique_id: String

func _ready() -> void:
	body_entered.connect(_body_entered)
	body_exited.connect(_body_exited)
	unique_id = str(get_instance_id())

func _body_entered(body: Node3D):
	if not AttributeHelper.has_attributes(body):
		return
	
	var attributes := AttributeHelper.get_attributes(body)
	
	# Apply all modifiers to matching attributes
	for attribute_type in attribute_modifiers:
		var modifier = attribute_modifiers[attribute_type]
		if attributes.has(attribute_type):
			var attribute = attributes[attribute_type]
			var modifier_key = unique_id
			attribute.add_modifier(modifier_key, modifier)

func _body_exited(body: Node3D):
	if not AttributeHelper.has_attributes(body):
		return
	
	var attributes := AttributeHelper.get_attributes(body)
	
	# Remove all modifiers from matching attributes
	for attribute_type in attribute_modifiers:
		if attributes.has(attribute_type):
			var attribute = attributes[attribute_type]
			var modifier_key = unique_id
			attribute.remove_modifier(modifier_key)
