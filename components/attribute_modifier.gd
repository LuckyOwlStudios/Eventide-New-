class_name AttributeMod extends Resource

@export var _type: int # What we are affecting (using int for flexibility)
@export var _id: String # A Unique identifier for it
@export var _value: float # By how much are we changing
@export var _operation: OPERATION_TYPE
@export var _source: String # What gave this modifier (optional)

enum OPERATION_TYPE {
	ADD_VALUE,
	ADD_MULTIPLIED_BASE,
	ADD_MULTIPLIED_TOTAL
}

## We make the "attribute_target" an integer as a really clever workaround instead of defining the exact variable we want to change. 
## We do this because each component has a bunch of different variables modifiers can change, and there's no way of knowing from here.
## So we define the various types in each component as enums (So we know what they are), and then that gets translated to an integer here! 
func _init(attribute_target: int, modifier_id: String, modifier_value: float, modifier_operation: OPERATION_TYPE, modifier_source: String = ""):
	_type = attribute_target
	_id = modifier_id
	_value = modifier_value
	_operation = modifier_operation
	_source = modifier_source

## Add a new attribute modifier
@warning_ignore("shadowed_variable")
static func add_attribute(node_with_attribute_dict: Object, type: int, id: String, value: float, operation: AttributeMod.OPERATION_TYPE, source: String = "") -> void:
	var modifier = AttributeMod.new(type, id, value, operation, source)
	node_with_attribute_dict.attributes[id] = modifier
	
	# Call recalculate_attributes if the node has that method
	if node_with_attribute_dict.has_method("recalculate_attributes"):
		node_with_attribute_dict.recalculate_attributes()

## Remove an attribute modifier by ID
@warning_ignore("shadowed_variable")
static func remove_attribute(node_with_attribute_dict: Object, id: String) -> bool:
	if node_with_attribute_dict.attributes.has(id):
		node_with_attribute_dict.attributes.erase(id)
		
		# Call recalculate_attributes if the node has that method
		if node_with_attribute_dict.has_method("recalculate_attributes"):
			node_with_attribute_dict.recalculate_attributes()
		
		return true
	return false

## Remove all attributes from a specific source
@warning_ignore("shadowed_variable")
static func remove_attributes_from_source(node: Node, attributes: Dictionary, source: String) -> int:
	var removed_count = 0
	var keys_to_remove = []
	
	for key in attributes.keys():
		if attributes[key]._source == source:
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
		if modifier._type == attribute_type:
			match modifier._operation:
				AttributeMod.OPERATION_TYPE.ADD_VALUE:
					add_values += modifier._value
				AttributeMod.OPERATION_TYPE.ADD_MULTIPLIED_BASE:
					base_multipliers += modifier._value
				AttributeMod.OPERATION_TYPE.ADD_MULTIPLIED_TOTAL:
					total_multipliers *= (1.0 + modifier._value)
	
	# Apply operations in order: base + flat additions + base multipliers, then total multipliers
	var result = base_value + add_values + (base_value * base_multipliers)
	result *= total_multipliers
	
	return result

## Get all attribute modifiers of a specific type
static func get_attributes_by_type(attributes: Dictionary, attribute_type: int) -> Array[AttributeMod]:
	var result: Array[AttributeMod] = []
	for modifier in attributes.values():
		if modifier._type == attribute_type:
			result.append(modifier)
	return result

## Check if we have any attributes from a specific source
static func has_attributes_from_id(attributes: Dictionary, id: String) -> bool:
	for modifier in attributes.values():
		if modifier._id == id:
			return true
	return false
