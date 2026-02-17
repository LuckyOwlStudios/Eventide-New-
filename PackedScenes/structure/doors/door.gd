class_name Door
extends Node3D

@export var open: bool:
	set(value):
		open = value
		if value and can_open():
			change_state(value)
		elif not value and can_close():
			change_state(value)

func can_open() -> bool:
	return true

func can_close() -> bool:
	return true

func change_state(is_open: bool):
	pass
