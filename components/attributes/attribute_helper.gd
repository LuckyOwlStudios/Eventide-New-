class_name AttributeHelper

enum TYPE {
	HEALTH,
	STAMINA
}

static func has_attributes(node: Node) -> bool:
	return node.get("attributes") is Dictionary[TYPE, Attribute]

static func get_attributes(node: Node) -> Dictionary[TYPE, Attribute]:
	return node.get("attributes")
