class_name World
extends Node3D

## The amount of jumps this session has
var jump_count: int

@onready var main_ship: MainShip = $MainShip
@onready var system_handler: SystemHandler = $SystemHandler
@onready var cosmic_meter: CosmicMeterAttribute = $CosmicMeterAttribute
@onready var jump_handler: JumpHandler = $JumpHandler

func _ready() -> void:
	WorldHandler.world = self
	EventHandler.world_started.emit(self)

func new_game():
	system_handler.change_system(0)
	cosmic_meter.set_value(0)

# Remove all characters that are not in the ship
func remove_characters():
	var characters := get_tree().get_nodes_in_group("Characters")
	for character in characters:
		if character is AdvancedCharacterBody3D:
			if character.in_ship:
				character.queue_free()

# TO BE REMOVED
func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("uh"):
		AudioManager.play_raytraced_sound(AudioManager.WARP_DRIVE_SPOOLING, Vector3(0, 3, 0), AudioManager.BUS.RAYTRACED_REVERB)
	if Input.is_action_just_pressed("debug_update_system"):
		system_handler.change_system(0)

func jump():
	if can_jump():
		jump_handler.initiate_jump()

## Returns if the ship can jump to a new system
func can_jump() -> bool:
	return jump_handler.jump_state == jump_handler.JUMP_STATE.NONE

## Returns if the ship is jumping to a new system
func is_jumping() -> bool:
	return jump_handler.jump_state == jump_handler.JUMP_STATE.JUMPING

func get_system() -> System:
	return system_handler.current_system
