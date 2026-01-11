class_name AttributeModifier extends Node

var type: int # What we are affecting (using int for flexibility)
var id: String # A Unique identifier for it
var value: float # By how much are we changing
var operation: OPERATION_TYPE
var source: String # What gave this modifier (optional)

enum OPERATION_TYPE {
	ADD_VALUE,
	ADD_MULTIPLIED_BASE,
	ADD_MULTIPLIED_TOTAL
}

## We make the "attribute_target" an integer as a really clever workaround instead of defining the exact variable we want to change. 
## We do this because each component has a bunch of different variables modifiers can change, and there's no way of knowing from here.
## So we define the various types in each component as enums (So we know what they are), and then that gets translated to an integer here! 
func _init(attribute_target: int, modifier_id: String, modifier_value: float, modifier_operation: OPERATION_TYPE, modifier_source: String = ""):
	type = attribute_target
	id = modifier_id
	value = modifier_value
	operation = modifier_operation
	source = modifier_source

## Add a new attribute modifier
@warning_ignore("shadowed_variable")
static func add_attribute(component: AttributableComponent, type: int, id: String, value: float, operation: AttributeModifier.OPERATION_TYPE, source: String = "") -> void:
	var modifier = AttributeModifier.new(type, id, value, operation, source)
	component.attributes[id] = modifier
	
	# Call recalculate_attributes if the node has that method
	if component.has_method("recalculate_attributes"):
		component.recalculate_attributes()

## Remove an attribute modifier by ID
@warning_ignore("shadowed_variable")
static func remove_attribute(component: AttributableComponent, id: String) -> bool:
	if component.attributes.has(id):
		component.attributes.erase(id)
		
		# Call recalculate_attributes if the node has that method
		if component.has_method("recalculate_attributes"):
			component.recalculate_attributes()
		
		return true
	return false

## Remove all attributes from a specific source
@warning_ignore("shadowed_variable")
static func remove_attributes_from_source(node: Node, attributes: Dictionary, source: String) -> int:
	var removed_count = 0
	var keys_to_remove = []
	
	for key in attributes.keys():
		if attributes[key].source == source:
			keys_to_remove.append(key)
			removed_count += 1
	
	for key in keys_to_remove:
		attributes.erase(key)
	
	if removed_count > 0:
		# Call recalculate_attributes if the node has that method
		if node.has_method("recalculate_attributes"):
			node.recalculate_attributes()
	
	return removed_count

## Calculate the final value for an attribute type
static func calculate_attribute_value(attributes: Dictionary, attribute_type: int, base_value: float) -> float:
	var add_values: float = 0.0
	var base_multipliers: float = 0.0
	var total_multipliers: float = 1.0
	
	# Collect all modifiers for this attribute type
	for modifier in attributes.values():
		if modifier.type == attribute_type:
			match modifier.operation:
				AttributeModifier.OPERATION_TYPE.ADD_VALUE:
					add_values += modifier.value
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_BASE:
					base_multipliers += modifier.value
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_TOTAL:
					total_multipliers *= (1.0 + modifier.value)
	
	# Apply operations in order: base + flat additions + base multipliers, then total multipliers
	var result = base_value + add_values + (base_value * base_multipliers)
	result *= total_multipliers
	
	return result

## Get all attribute modifiers of a specific type
static func get_attributes_by_type(attributes: Dictionary, attribute_type: int) -> Array[AttributeModifier]:
	var result: Array[AttributeModifier] = []
	for modifier in attributes.values():
		if modifier.type == attribute_type:
			result.append(modifier)
	return result

## Check if we have any attributes from a specific source
@warning_ignore("shadowed_variable")
static func has_attributes_from_source(attributes: Dictionary, source: String) -> bool:
	for modifier in attributes.values():
		if modifier.source == source:
			return true
	return false

## Get debug info about current attributes
static func get_attributes_debug_info(component: AttributableComponent, target_enum_names: Dictionary = {}) -> String:
	var info = "=== " + component.get_class() + " Attributes ===\n"
	
	if component.attributes.is_empty():
		info += "No active attributes\n"
	else:
		info += "Active Attributes:\n"
		for attr_id in component.attributes.keys():
			var modifier = component.attributes[attr_id]
			
			# Try to get readable name for the attribute type
			var type_name = str(modifier.type)
			if target_enum_names.has(modifier.type):
				type_name = target_enum_names[modifier.type]
			
			var op_name = ""
			match modifier.operation:
				AttributeModifier.OPERATION_TYPE.ADD_VALUE:
					op_name = "ADD_VALUE"
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_BASE:
					op_name = "ADD_MULTIPLIED_BASE"
				AttributeModifier.OPERATION_TYPE.ADD_MULTIPLIED_TOTAL:
					op_name = "ADD_MULTIPLIED_TOTAL"
			
			info += "- " + attr_id + " [" + type_name + ", " + op_name + "]: " + str(modifier.value)
			if modifier.source != "":
				info += " from " + modifier.source
			info += "\n"
	
	return info
