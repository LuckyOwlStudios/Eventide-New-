## Used to manually toggle the power state of the room they belong to.
class_name BreakerSwitch 
extends Node3D

@export var room: Room
@export var rotation_speed: float = 5.0  # How fast the lever rotates
var on: bool

@onready var interactable_object: InteractableObject = $InteractableObject
@onready var lever: Node3D = $breaker_switch/lever

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if not room:
		var possible_room: Node3D = get_parent()
		if possible_room is Room:
			room = possible_room
	interactable_object.interacted.connect(use)
	interactable_object.set_prompt_callback(prompt)
	interactable_object.cooldown_time = 0.0
	update_lever_rotation()

# Instantly set lever rotation without smoothing
func update_lever_rotation() -> void:
	lever.rotation.x = deg_to_rad(-45) if on else deg_to_rad(45)

func use(_player: Player):
	on = !on
	if room:
		room.breaker_switch_used.emit()

@warning_ignore("unused_parameter")
func prompt(player: Player) -> String:
	if on:
		return "TURN OFF"
	else:
		return "TURN ON"

func _process(delta: float) -> void:
	# Smoothly rotate lever to target position
	var target_rotation: float = deg_to_rad(-45) if on else deg_to_rad(45)
	lever.rotation.x = lerp_angle(lever.rotation.x, target_rotation, rotation_speed * delta)
