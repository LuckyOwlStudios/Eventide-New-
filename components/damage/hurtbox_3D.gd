## Gets hurt by [HitBox3D]
## This component can be linked to a [HealthContainer] to damage it or
## have it's [signal HurtBox3D.hurt] connected to by another node for more basic functionality
class_name HurtBox3D
extends Area3D

signal was_hurt(damage: int)

@export var health_container: HealthContainer

func _ready() -> void:
	
	set_collision_layer_value(1, false)
	set_collision_layer_value(6, true)
	
	set_collision_mask_value(1, false)
	set_collision_mask_value(5, true)

func hurt(damage: float):
	was_hurt.emit(damage)
	if health_container:
		health_container.decrease_health(damage, false)
