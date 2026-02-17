class_name MiningLaser
extends RayCast3D

@export var cast_speed: float = 1000
@export var max_length: float = 20
@export var _is_casting: bool = false: 
	set = _set_is_casting

func _set_is_casting(value: bool):
	if _is_casting == value:
		return
	_is_casting = value
	set_physics_process(_is_casting)
	if not _is_casting:
		target_position.z = 0

func _ready() -> void:
	
	# Set detections
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, true)
	set_collision_mask_value(6, true)

func _process(_delta: float) -> void:
	if Input.is_action_pressed("shoot"):
		_is_casting = true
		if is_colliding():
			var collider: Object = get_collider()
			if collider is HurtBox3D:
				collider.hurt(1)
	else:
		_is_casting = false

func _physics_process(delta: float) -> void:
	target_position.z = move_toward(target_position.z, -max_length, cast_speed * delta)
