extends Node

func try_and_find_set_node(node: Node, property_name: String, type: Variant) -> bool:
	if not node.get(property_name):
		var possible_value_to_set: Node = get_child_of_type(node, type)
		if possible_value_to_set and is_instance_of(possible_value_to_set, type):
			node.set(property_name, possible_value_to_set)
			return true
	return false

## Used to get a child of a node of a certain Type.
## This is a more powerful alternative to
func get_child_of_type(node: Node, type: Variant):
	for child in node.get_children():
		if is_instance_of(child, type):
			return child
	return null

func get_time_format(time: int) -> String:
	if time < 0:
		return "Never"
	elif time == 0:
		return "Full"
	elif time < 60:
		return "%ds" % int(time)
	else:
		@warning_ignore("integer_division")
		var minutes = int(time / 60)
		var seconds = int(time) % 60
		return "%dm %ds" % [minutes, seconds]
