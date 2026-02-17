@tool
class_name MoverNode3D
extends Node3D

signal finished_moving

enum MOVEMENT_TYPE {
	LINEAR,
	LERP
}

@export var move_to_end: bool = false:
	set(value):
		if move_to_end != value:  # Only update if actually changing
			move_to_end = value
			is_moving = true
			update_destination(move_to_end)
@export var target_node: Node3D
@export var end_offset: Vector3  # Offset in global/world space
@export var movement_type: MOVEMENT_TYPE = MOVEMENT_TYPE.LINEAR
@export var speed: float = 1.0

var original_local_position: Vector3
var target_position: Vector3
var is_moving: bool = false

func _ready() -> void:
	if target_node:
		original_local_position = target_node.position

func _physics_process(delta: float) -> void:
	if not target_node or not is_moving:
		return
	
	match movement_type:
		MOVEMENT_TYPE.LINEAR:
			target_node.position = target_node.position.move_toward(target_position, speed * delta)
		MOVEMENT_TYPE.LERP:
			target_node.position = target_node.position.lerp(target_position, speed * delta)
	
	# Stop moving when close enough
	if target_node.position.distance_to(target_position) < 0.01:
		target_node.position = target_position
		is_moving = false
		finished_moving.emit()

func update_destination(moved):
	if moved:
		var global_target = target_node.position + end_offset
		target_position = global_target
	else:
		target_position = original_local_position

func move_to_end_position() -> void:
	move_to_end = true
	is_moving = true
	update_destination(true)

func move_to_original_position() -> void:
	move_to_end = false
	is_moving = true
	update_destination(false)
