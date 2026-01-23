class_name GameSession
extends Node3D

## The current star system the ship is in
var system: System
## The amount of jumps this session has
var jump_count: int

@onready var main_ship: MainShip = $MainShip
@onready var system_handler: SystemHandler = $SystemHandler

func _ready() -> void:
	new_game()

func new_game():
	system_handler.change_system(jump_count)

func jump():
	jump_count += 1
	remove_characters()
	remove_satellites()
	system_handler.change_system(jump_count)
	EventHandler.ship_jumps.emit(jump_count)

# Remove all characters that are not in the ship
func remove_characters():
	var characters := get_tree().get_nodes_in_group("Characters")
	for character in characters:
		if character is AdvancedCharacterBody3D:
			if character.in_ship:
				character.queue_free()

# Remove all celestial objects
func remove_satellites():
	var satellites := get_tree().get_nodes_in_group("Satellites")
	for satellite in satellites:
		satellite.queue_free()

# TO BE REMOVED
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("close"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
