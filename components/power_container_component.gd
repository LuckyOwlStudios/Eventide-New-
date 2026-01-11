## This node acts like a battery for all power related things
class_name PowerContainerComponent 
extends Node

@export var debug: bool = false

## When this container loses its power!
@warning_ignore("unused_signal")
signal power_lost
@warning_ignore("unused_signal")
signal power_gained

## The amount of energy this container can hold
@export var power_capacity: float
var powerChangeEachFrame := 0.0 # This is the calculated power change each frame
var power_level: float
var on: bool

func _process(_delta: float) -> void:
	power_level += powerChangeEachFrame
	power_level = clamp(power_level, 0, power_capacity) # Make sure the power does go below or exceed the limit.
	if debug:
		print(power_level)
