class_name MouseInputComponent extends Node

@export var character: AdvancedCharacterBody3D

@export var pitch_clamp: Vector2 = Vector2(-90,90)
@export var zoom_speed: float = 2.0
@export var min_fov: float = 10.0
@export var max_fov: float = 90.0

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
	if character:
		rotate_object(character.yaw, character.pitch, delta)

func rotate_object(yaw: Node3D, pitch: Node3D, delta: float):
	if mouse_delta != Vector2.ZERO:
		# Fix: Apply yaw rotation to the player instead of CameraHandler
		yaw.rotation.y -= mouse_delta.x * mouse_sensitivity * delta
		# Apply pitch rotation as usual
		pitch.rotate_x(-mouse_delta.y * mouse_sensitivity * delta)
		pitch.rotation_degrees.x = clamp(pitch.rotation_degrees.x, pitch_clamp.x, pitch_clamp.y)
		mouse_delta = Vector2.ZERO

func handle_zoom(camera: Camera3D, delta: float):
	var zoom_input = 0.0
	
	if Input.is_action_pressed("move_forward"):
		zoom_input -= 1.0  # Zoom in (decrease FOV)
	if Input.is_action_pressed("move_backward"):
		zoom_input += 1.0  # Zoom out (increase FOV)
	
	if zoom_input != 0.0:
		var new_fov = camera.fov + (zoom_input * zoom_speed * delta * 10)  # *10 for more noticeable speed
		camera.fov = clamp(new_fov, min_fov, max_fov)
