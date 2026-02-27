## This node rotates objects based on mouse input
class_name MouseInputRotator extends Node

## The nodes we will rotate left to right
@export var yaw_nodes: Array[Node3D]
## The nodes we will rotate up and down
@export var pitch_nodes: Array[Node3D]
## The minimum and maximum pitch we can rotate
@export var pitch_clamp: Vector2 = Vector2(-90,90)
## The maximum yaw we can rotate (zero means no limit)
@export var yaw_clamp: float = 0

var mouse_sensitivity: float = .1
var mouse_delta: Vector2

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

# Ran when the player does anything, at all. Useful to detect things like mouse movements
func _unhandled_input(event):
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		# Otherwise, do the code
		mouse_delta += event.relative

func _physics_process(delta: float) -> void:
	if yaw_nodes.is_empty() or pitch_nodes.is_empty():
		return
	if mouse_delta != Vector2.ZERO:
		# Apply yaw rotation with proper clamping
		for yaw_node in yaw_nodes:
			var yaw_change = -mouse_delta.x * mouse_sensitivity * delta
			
			if yaw_clamp > 0:
				# Apply the rotation change
				yaw_node.rotation.y += yaw_change
				# Then clamp the TOTAL rotation, not just the change
				yaw_node.rotation_degrees.y = clamp(yaw_node.rotation_degrees.y, -yaw_clamp, yaw_clamp)
			else:
				# No limits - normal rotation
				yaw_node.rotation.y += yaw_change
		
		# Apply pitch rotation as usual
		for pitch_node in pitch_nodes:
			pitch_node.rotate_x(-mouse_delta.y * mouse_sensitivity * delta)
			pitch_node.rotation_degrees.x = clamp(pitch_node.rotation_degrees.x, pitch_clamp.x, pitch_clamp.y)
		mouse_delta = Vector2.ZERO
