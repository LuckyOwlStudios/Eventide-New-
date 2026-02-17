class_name Player 
extends WalkingCharacterBody3D

const BULLET = preload("uid://cy3x75afqydhs")
@onready var camera: CameraEffects = $Yaw/Pitch/CameraEffects

func _process(_delta: float) -> void:
	super._process(_delta)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	_slide_camera_smooth_back_to_origin(delta)

var _saved_camera_global_pos = null
func save_camera_pos_for_smoothing():
	if _saved_camera_global_pos == null:
		_saved_camera_global_pos = pitch.global_position

# For stairs, as we try and smooth it when a player teleports up/down stairs
func _slide_camera_smooth_back_to_origin(delta):
	if _saved_camera_global_pos == null: return
	pitch.global_position.y = _saved_camera_global_pos.y
	pitch.position.y = clampf(pitch.position.y, -0.7, 0.7) # Clamp incase teleported
	var move_amount = max(self.velocity.length() * delta, walk_speed/2 * delta)
	pitch.position.y = move_toward(pitch.position.y, 0.0, move_amount)
	_saved_camera_global_pos = pitch.global_position
	if pitch.position.y == 0:
		_saved_camera_global_pos = null # Stop smoothing camera

func _input(event: InputEvent) -> void:
	super._input(event)
	if Input.is_action_just_pressed("close"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
