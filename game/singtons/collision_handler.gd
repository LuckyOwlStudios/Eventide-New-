class_name CollisionHandler

const WORLD = 1
const CHARACTERS = 2
const ITEMS = 3
const PROJECTILES = 4
const HITBOX = 5
const HURTBOX = 6
const TRIGGERS = 7
const SENSORS = 8

static func set_collision_layers_to_be_in(object: CollisionObject3D, ...layers: Array):
	for layer in layers:
		if layer is int:
			object.set_collision_layer_value(layer, true)

static func set_collision_layers_to_scan_for(object: CollisionObject3D, ...layers: Array):
	for layer in layers:
		if layer is int:
			object.set_collision_mask_value(layer, true)
