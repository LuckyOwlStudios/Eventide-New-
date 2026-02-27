## This node allows the hosted node to be able to sit down
class_name SittableHandler
extends Node

signal sits_down(seat: Sittable)
signal stands_up()

@export var subject: Node3D

var seat: Sittable:
	set(value):
		seat = value
		if seat:
			is_sitting = true
			sits_down.emit(seat)
		else:
			is_sitting = false
			stands_up.emit()
var is_sitting: bool

func _ready() -> void:
	if not subject:
		subject = get_parent()

func _input(event: InputEvent) -> void:
	if Input.is_action_pressed("crouch") and is_sitting and seat:
		seat.stand_up(subject)
